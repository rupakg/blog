"""Checks for posts and glossary entries. Run it through check-posts.sh.

FAIL: a missing description, a broken internal link or image, unreadable front
matter, or a check that could not run. Everything else is a warning.
"""
import glob
import os
import re
import socket
import subprocess
import sys
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from urllib.parse import unquote

import yaml

SITE = "rupakganguly.com"
MAX_IMAGE = 500 * 1024

# The spelling to use where the site has two, or two words for the same thing.
PREFERRED = {
    "tags": ["docker", "Strapi", "Agents", "Chatbots", "Development", "DockerCon",
             "Learnings", "newsletter", "alexa skill", "agentic-commerce-protocol"],
    "categories": ["Business", "DevOps", "Development", "alexa skill"],
}
SAME_AS = {
    "tags": {"newsletters": "newsletter", "alexa": "alexa skill", "acp": "agentic-commerce-protocol"},
    "categories": {"alexa": "alexa skill"},
}

# Text the archetypes put in a new file.
LEFTOVERS = ["A augue nunc lacus", "![header image]()", "*[Photo by ]*",
             "In this post we will build ....", "A brief paragraph explaining the glossary item."]
DEFAULT_KEYWORDS = [["serverless", "AWS"], ["k1", "k2"]]

failures = warnings = 0


def report(level, path, line, message):
    global failures, warnings
    if level == "FAIL":
        failures += 1
    else:
        warnings += 1
    print(f"{level}  {path}:{line}  {message}")
    if os.environ.get("GITHUB_ACTIONS") == "true":
        escaped = message.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")
        kind = "error" if level == "FAIL" else "warning"
        print(f"::{kind} file={path},line={line}::{escaped}")


def read(path):
    """Front matter, body, and the line number the body starts on."""
    with open(path, encoding="utf-8") as f:
        text = f.read()
    match = re.match(r"---[ \t]*\n(.*?)\n---[ \t]*\n", text, re.S)
    if not match:
        raise ValueError("no YAML front matter")
    meta = yaml.safe_load(match.group(1))
    if not isinstance(meta, dict):
        raise ValueError("front matter is not a list of fields")
    return meta, text[match.end():], text[:match.end()].count("\n") + 1


def terms(meta, field):
    value = meta.get(field) or []
    return [str(v).strip() for v in (value if isinstance(value, list) else [value])]


def split_code(body, first):
    """Lines outside code blocks as (number, text), and the opening fences."""
    prose, fences, fence = [], [], None
    for number, line in enumerate(body.split("\n"), first):
        mark = re.match(r"\s*(?:>\s*)*(`{3,}|~{3,})(.*)$", line)
        if fence:
            if mark and mark.group(1).startswith(fence) and not mark.group(2).strip():
                fence = None
        elif mark and not (mark.group(1)[0] == "`" and "`" in mark.group(2)):
            fence = mark.group(1)
            fences.append((number, mark.group(2).strip()))
        else:
            prose.append((number, line))
    return prose, fences


def check_description(path, meta, others):
    description = str(meta.get("description") or "").strip()
    if not description:
        report("FAIL", path, 1, "description is missing")
        return
    if not 120 <= len(description) <= 160:
        report("WARN", path, 1, f"description is {len(description)} characters; aim for 120 to 160")
    if description.lower() == str(meta.get("title", "")).strip().lower():
        report("WARN", path, 1, "description is the same as the title")
    for other, data in others.items():
        if str(data.get("description") or "").strip() == description:
            report("WARN", path, 1, f"description is the same as in {other}")
    keywords = terms(meta, "keywords")
    if not keywords:
        report("WARN", path, 1, "keywords are missing")
    elif keywords in DEFAULT_KEYWORDS:
        report("WARN", path, 1, "keywords are the archetype's default")


def check_terms(path, meta, others):
    for field in ("tags", "categories"):
        mine = terms(meta, field)
        used = {t for data in others.values() for t in terms(data, field)}
        preferred = {t.lower(): t for t in PREFERRED[field]}
        kind = "tag" if field == "tags" else "category"
        if not [t for t in mine if t]:
            report("WARN", path, 1, f"{field} are missing")
        for term in sorted({t for t in mine if mine.count(t) > 1}):
            report("WARN", path, 1, f"{kind} '{term}' is listed twice")
        for term in dict.fromkeys(t for t in mine if t):
            better = SAME_AS[field].get(term.lower()) or preferred.get(term.lower())
            same = sorted(u for u in used if u.lower() == term.lower())
            if better:
                if better != term:
                    report("WARN", path, 1, f"{kind} '{term}': use '{better}'")
            elif same and term not in same:
                report("WARN", path, 1, f"{kind} '{term}': the site spells it '{same[0]}'")
            elif not same:
                report("WARN", path, 1, f"{kind} '{term}' is new; check no existing one fits")


def check_structure(path, meta, body, first, prose, fences):
    if meta.get("draft"):
        report("WARN", path, 1, "draft is true, so it will not be published")
    if "<!--more-->" not in body:
        report("WARN", path, first, "no <!--more--> marker")
    for number, info in fences:
        if not info or info.startswith("{"):
            report("WARN", path, number, "code block has no language")
    level = 1
    for number, line in prose:
        heading = re.match(r"(#{1,6})\s+(.*)", line)
        if heading:
            depth = len(heading.group(1))
            if depth == 1:
                report("WARN", path, number, "'#' heading: the title is the h1, start at '##'")
            elif depth > level + 1:
                report("WARN", path, number, f"heading level jumps from {level} to {depth}")
            level = depth
        for leftover in LEFTOVERS:
            if leftover in line:
                report("WARN", path, number, f"left from the archetype: {leftover}")
        for alt, target in re.findall(r"!\[([^\]]*)\]\(\s*<?([^)\s>]*)", line):
            if not alt.strip():
                report("WARN", path, number, f"image has no alt text: {target}")
            image = os.path.join("static", unquote(target).lstrip("/"))
            if target.startswith("/img/") and os.path.isfile(image) and os.path.getsize(image) > MAX_IMAGE:
                report("WARN", path, number, f"{image} is {os.path.getsize(image) // 1024} KB")


def check_internal_links(path, prose, built):
    pattern = (r"(?:\]\(\s*<?|\b(?:href|src)\s*=\s*[\"']|^\s*\[[^\]]+\]:\s*<?|<(?=https?:))"
               r"((?:https?://(?:www\.)?" + re.escape(SITE) + r")?/(?!/)[^)\s\"'<>]*)")
    for number, line in prose:
        for link in re.findall(pattern, re.sub(r"`[^`]*`", "", line)):
            target = re.sub(r"^https?://[^/]+", "", link)
            target = unquote(re.split(r"[?#]", target)[0]).strip("/")
            if target and target not in built:
                report("FAIL", path, number, f"broken internal link: {link}")


def external_links(prose):
    pattern = r"https?://(?:[^][\s()\"'<>`]|\([^\s()\"'<>`]*\))+"
    for number, line in prose:
        for url in re.findall(pattern, re.sub(r"`[^`]*`", "", line)):
            url = url.rstrip(".,;:*_")
            host = re.sub(r"^https?://([^/:?#]*).*", r"\1", url)
            if host not in (SITE, "www." + SITE, "localhost", "127.0.0.1"):
                yield number, url


def fetch(url):
    """None if the link works, otherwise what is wrong with it."""
    request = urllib.request.Request(url.split("#")[0], headers={"User-Agent": "Mozilla/5.0 (link check)"})
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            return "check by hand (202)" if response.status == 202 else None
    except urllib.error.HTTPError as error:
        if error.code in (404, 410):
            return f"dead link ({error.code})"
        return f"check by hand ({error.code})"
    except Exception as error:  # DNS, TLS, timeout, malformed URL
        reason = getattr(error, "reason", None)
        if isinstance(reason, socket.gaierror) and reason.errno == socket.EAI_NONAME:
            return "dead link (no such host)"
        return f"check by hand ({getattr(error, 'reason', error)})"


def check_spelling(path):
    result = subprocess.run(["codespell", "--", path], capture_output=True, text=True)
    found = re.findall(r"^.*?:(\d+): (.*)$", result.stdout, re.M)
    # codespell exits 65 when it finds something.
    if result.returncode not in (0, 65) or (result.returncode == 65 and not found):
        report("FAIL", path, 1, f"spelling check did not run: {result.stderr.strip()}")
    for number, message in found:
        report("WARN", path, int(number), f"spelling: {message}")


def main():
    with open(sys.argv[1], encoding="utf-8") as f:
        built = {line.strip().removeprefix("./") for line in f}

    everything = {}
    for name in glob.glob("content/posts/**/*.md", recursive=True) + glob.glob("content/glossary/**/*.md", recursive=True):
        if not name.endswith("_index.md"):
            try:
                everything[name] = read(name)[0]
            except (ValueError, yaml.YAMLError):
                pass  # reported if it is one of the files being checked

    for path in map(os.path.normpath, sys.argv[2:]):
        try:
            meta, body, first = read(path)
        except (OSError, ValueError, yaml.YAMLError) as error:
            report("FAIL", path, 1, f"cannot read it: {error}")
            continue
        others = {name: data for name, data in everything.items() if name != path}
        prose, fences = split_code(body, first)
        check_description(path, meta, others)
        check_terms(path, meta, others)
        check_structure(path, meta, body, first, prose, fences)
        check_internal_links(path, prose, built)
        check_spelling(path)
        links = list(external_links(prose))
        urls = sorted({url for _, url in links})
        with ThreadPoolExecutor(8) as pool:
            results = dict(zip(urls, pool.map(fetch, urls)))
        for number, url in dict.fromkeys(links):
            if results[url]:
                report("WARN", path, number, f"{results[url]}: {url}")

    print(f"check-posts: {len(sys.argv) - 2} file(s), {failures} failure(s), {warnings} warning(s)")
    sys.exit(1 if failures else 0)


if __name__ == "__main__":
    main()
