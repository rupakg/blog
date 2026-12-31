---
name: hugo-blog
description: Run this Hugo blog's commands in Docker - dev server, PR preview, build check, new post, new glossary entry, ready-to-deploy checks, Medium cross-post, stop. Use when asked to run, preview or build the blog, to start a post or glossary entry, or when a post or glossary entry is ready to check, commit, open a PR for or deploy.
argument-hint: <dev|preview [PR|branch]|build|new-post <title>|new-glossary <term>|ready [path]|crosspost <path> [dry]|stop>
allowed-tools: Bash
---

# Blog commands

Arguments: `$ARGUMENTS`

The first word is the subcommand; the rest is its argument. With no arguments, list the subcommands. If the user asks for more after the subcommand, do that once the command has run.

## Before any command

Run from the repo root: `cd "$(git rev-parse --show-toplevel)"`.

Every command except `preview` and `stop` needs the image. Build it first; it is cached, so this is cheap (the `Dockerfile` sets the Hugo version):

```bash
docker build -t blog .
```

## Slugs

`new-post` and `new-glossary` take a title or a slug. The slug is that text in lowercase, punctuation removed, with hyphens for spaces: `"My Year: 2026's Books"` becomes `my-year-2026s-books`. Never put the raw title in a file or branch name.

## dev

Dev server at http://localhost:1313, serving the current checkout. Drafts and future-dated posts are shown.

```bash
docker run -d --rm --name blog-dev -p 1313:1313 -v "$(pwd):/site" blog
curl -fs -o /dev/null --retry 30 --retry-delay 1 --retry-all-errors http://localhost:1313/ && docker logs blog-dev
```

If the port or the name is taken, a dev server or a preview is already running: say which, and ask before stopping it. If the server does not come up, the container is gone with its log; run it again without `-d` to see the error.

## preview [PR number | branch]

Serves what is pushed to GitHub, without changing the current checkout: `origin/master` with no argument, otherwise the PR or branch.

```bash
bash scripts/preview.sh <PR number or branch, or nothing>
```

Report what it serves, and any unmerged PRs or warnings it prints. Run it again after new commits or a merge. Just after a push, a PR can still resolve to the previous commit: check the commit it reports, and run it again if it is old. It replaces an earlier preview, but fails if the dev server holds port 1313.

## build

Production build into `public/`, as a check. It publishes nothing: merging a PR into `master` publishes. If Hugo exits with an error, report it.

```bash
docker run --rm -v "$(pwd):/site" blog hugo
```

## new-post <title or slug>

The post reaches `master` only through a PR.

1. **Always create a branch first**, from the latest `master`:

   ```bash
   git fetch origin && git switch --no-track -c post/<slug> origin/master
   ```

   If the branch exists or the switch fails, stop and ask. Never create the post on `master`.
2. Create the post:

   ```bash
   docker run --rm -v "$(pwd):/site" blog hugo new posts/<slug>.md
   ```

3. If a title was given, set `title:` to the user's wording.

Do not commit until asked.

## new-glossary <term or slug>

```bash
docker run --rm -v "$(pwd):/site" blog hugo new glossary/<slug>.md
```

If on `master`, create a branch before committing it (`glossary/<slug>`).

## ready [path]

Checks a post or glossary entry before it is deployed. Also run it before opening a PR that adds or changes one. With no path, check the files under `content/posts/` and `content/glossary/` that differ from `origin/master`, including new ones.

Read [ready-checks.md](ready-checks.md) and follow it.

## crosspost <path> [dry]

`<path>` is relative to `content/`, such as `posts/my-post.md`. Without `dry`, this creates a draft on Medium: only leave `dry` out when the user did not ask for a dry run.

```bash
docker run --rm -v "$(pwd)/content:/site/content" blog npm run crosspost -- medium dry --path="<path>"
```

Remove `dry` to post. Mount only `content/`: mounting the whole repo hides the image's `node_modules`.

The script needs the `MEDIUM_*` values from `.env` (see `.env.example`), even for a dry run, and reads them from the image. Without them it fails with `Missing required parameter "clientId"`; tell the user. It exits 0 on some failures, so read the output.

## stop

Stops the dev server and the preview:

```bash
ids=$( { docker ps -q --filter ancestor=blog; docker ps -q --filter 'name=^blog-(dev|preview)$'; } | sort -u )
if [ -n "$ids" ]; then echo "$ids" | xargs docker stop; else echo "Nothing to stop"; fi
```
