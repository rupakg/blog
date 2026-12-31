# Checks for a post or glossary entry that is ready to deploy

Do all three, then report once: a table of check, result (`pass`, `fix` or `ask`) and what you found. Change nothing until the user picks what to fix.

- A check that could not run is reported as not run, never as a pass.
- On a post that is already published, do not change `title`, `slug`, the file name, heading text (headings make `#section` links), `date` or `lastmod`.

## 1. Run the script

```bash
bash .claude/skills/hugo-blog/scripts/check-posts.sh <files, or none for those that differ from origin/master>
```

It is the same script GitHub Actions runs on every PR (`.github/workflows/post-checks.yml`), and the rules are in `scripts/check_posts.py`. It checks spelling, description, keywords, tags and categories, internal and external links, and structure (`<!--more-->`, headings, code block languages, image alt text and size, archetype leftovers, `draft`).

`FAIL` (missing description, broken internal link or image, a check that could not run) blocks the PR. `WARN` does not; judge each one, as some are false alarms.

## 2. Read the file

The script cannot judge these:

- **Grammar:** wrong but correctly spelled words, grammar, doubled words, inconsistent names. List each fix as line, now, change to. Keep the author's voice: no restyling.
- **Description:** says what this post is actually about, with the main search term near the start, in one or two plain sentences. If it is missing or weak, propose one and give its length.
- **Tags and categories:** suggest existing terms first, then new ones only for a topic the site has no term for, and say which are new. Related posts match case-sensitively.
- **Links:** for a dead link, offer a new URL, a web.archive.org copy, or removing the link and keeping the text. The user decides. "check by hand" is often a site that refuses scripts.
- **Alt text and images:** the alt text describes the image; report originals the script flags as large.

## 3. Hugo version

This is about the repo, not the post: never block the post on it, and upgrade in its own branch and PR.

```bash
grep '^ARG HUGO_VERSION' Dockerfile; gh api repos/gohugoio/hugo/releases/latest -q '.tag_name, .html_url'
```

If there is a newer release, read its notes (and any between) and report breaking changes, deprecations that affect this theme, and new features worth using. Ask before upgrading. After an upgrade, compare the built site with the old one and compare `_default/rss.xml` with Hugo's (see `CLAUDE.md`).
