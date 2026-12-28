# CLAUDE.md

## Project Overview

Personal blog for https://rupakganguly.com — a Hugo static site deployed to GitHub Pages.

## Tech Stack

- **Hugo** static site generator with the **rupakg-blog** theme (in this repo, at `themes/rupakg-blog/`)
- **Node.js** for cross-posting scripts (Medium, Steem)
- Output is published via a Git submodule at `public/` pointing to `rupakg.github.io`

## Docker

All commands must be run inside the Docker container. Build the image first:

```
docker build -t blog .
```

## Commands

Prefer using the `/hugo-blog` Claude skill for all executions. The skill wraps each command in Docker automatically.

### Via `/hugo-blog` skill

- `/hugo-blog dev` — Start Hugo dev server at localhost:1313 (includes drafts and future-dated posts)
- `/hugo-blog preview` — Serve the merged `redesign` branch at localhost:1313 for user testing
- `/hugo-blog preview <PR number or branch>` — Same, for a phase PR before it is merged (e.g. `/hugo-blog preview 4`)
- `/hugo-blog build` — Build the site for production
- `/hugo-blog deploy` — Deploy the built site to GitHub Pages (run `build` first)
- `/hugo-blog new-post <slug>` — Create a new blog post from archetype
- `/hugo-blog new-glossary <slug>` — Create a new glossary entry
- `/hugo-blog crosspost <path>` — Cross-post to Medium (e.g. `/hugo-blog crosspost posts/my-post.md`)
- `/hugo-blog stop` — Stop the running blog container

### Via Docker directly

- `docker run -p 1313:1313 -v $(pwd):/site blog` — Start Hugo dev server at localhost:1313 (the image's default CMD includes `-D --buildFuture`, so drafts and future-dated posts render)
- `docker run --rm -v $(pwd):/site -v $(pwd)/public:/site/public blog hugo -t rupakg-blog` — Build the site for production
- `bash scripts/deploy.sh` — Deploy the built site to GitHub Pages (run build first)
- `docker run --rm -v $(pwd):/site blog hugo new posts/my-post.md` — Create a new blog post from archetype
- `docker run --rm -v $(pwd):/site blog hugo new glossary/my-glossary.md` — Create a new glossary entry
- `docker run --rm blog npm run crosspost -- medium --path="posts/my-post.md"` — Cross-post to Medium (add `dry` before `--path` for dry run)
- `docker stop $(docker ps -q --filter ancestor=blog)` — Stop the running blog container

## Content Structure

- `content/posts/` — Blog articles
- `content/glossary/` — Technical glossary entries
- `content/talks/` — Talk pages (metadata in `data/lists/talks.json`)
- `content/webinars/` — Webinar pages (metadata in `data/lists/webinars.json`)
- `content/about/` — About page

## Content Conventions

- Frontmatter is **YAML** with fields: title, description, date, lastmod, keywords, tags, categories, layout, type
- Use `<!--more-->` to mark the summary/read-more cutoff point
- Images go in `static/img/`
- Custom shortcodes: `{{<note>}}`, `{{<warning>}}`, `{{<fig src="" caption="" alt="">}}`, `{{<kbd>}}`, `{{<menu>}}`
- See `archetypes/default.md` and `archetypes/glossary.md` for post templates

## Layout & Templates

- `themes/rupakg-blog/layouts/_default/baseof.html` — Base page template
- `themes/rupakg-blog/layouts/partials/` — Reusable components (sidebar, footer, comments, etc.)
- `themes/rupakg-blog/layouts/shortcodes/` — Custom Hugo shortcodes
- `themes/rupakg-blog/layouts/partials/icons/` — Inline SVG icons (Font Awesome Free), used as `{{ partial "icons/github.html" . }}`
- `themes/rupakg-blog/static/` — Theme CSS, JavaScript and icons

Colors are tokens in `static/css/site.css`, with a light and a dark value (`light-dark()`). Add new colors there, not inline. The sidebar switch is `static/js/theme.js`.

Files in a root-level `layouts/` or `static/` override the theme, so keep theme files in the theme. Post images (`static/img/`) and `static/CNAME` stay at the root.

## Configuration

- `config.toml` — Hugo site configuration (theme, menus, social links, analytics)
- `.env` — Required for cross-posting (Medium/Steem credentials); see `.env.example`
- `.gitmodules` — Submodule for `public/` (GitHub Pages output)

## Deployment

The deploy script (`scripts/deploy.sh`) commits the `public/` submodule and pushes it to the GitHub Pages repo. Run the build command first — the script does not build. No CI/CD pipeline — deployment is manual.

### Future-dated posts in dev mode

The Docker image's dev server (`hugo server -D --buildFuture`) always renders drafts and future-dated posts, so a post scheduled ahead of today's date is still visible and testable at `localhost:1313` immediately after creation — no flag juggling needed. Production builds (`hugo -t rupakg-blog`, no `-D`/`--buildFuture`) correctly continue to exclude future-dated posts until their `date` arrives, which is the desired behavior for `/hugo-blog build` and deploy.

### Docker volume mounts (important)

All `docker run` commands that read or write source files (`dev`, `build`, `new-post`, `new-glossary`) must mount the repo root with `-v $(pwd):/site`. Without it, Hugo operates on the content baked into the image at `docker build` time, not your host edits — new posts silently 404 and don't appear in the index, and production builds silently omit them, even though the command appears to succeed.

### `public/` submodule is a detached HEAD, not a branch

The `public/` submodule checkout tracks a specific commit (detached HEAD), not `master`. This causes two failure modes if not handled:

1. **Stale base → merge conflicts.** If `public/` wasn't fetched/synced recently (e.g. deployed from another machine since), the Hugo build runs on an outdated tree and the resulting commit conflicts with `origin/master` on rebase, or the push is rejected outright. Fix: before building, `cd public && git fetch origin && git reset --hard origin/master` to sync to the true latest published state, then rebuild and rerun the deploy script.
2. **`git push origin master` pushes the wrong ref.** Because the submodule is detached, the local `master` branch pointer (if it exists at all) is often stale and unrelated to the commit you just made. `scripts/deploy.sh` pushes `HEAD:master` (not `master`) specifically to push the commit you're actually on, regardless of branch state.

After deploying, remember to also commit the updated submodule pointer, any new content files, and any new static assets in the **parent** blog repo, then push that too — the submodule push alone does not update the parent repo's reference to it.

## Testing

No automated tests are configured.
