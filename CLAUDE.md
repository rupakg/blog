# CLAUDE.md

## Project Overview

Personal blog for https://rupakganguly.com — a Hugo static site deployed to GitHub Pages.

## Tech Stack

- **Hugo** static site generator with the **rupakg-blog** theme (in this repo, at `themes/rupakg-blog/`)
- **Node.js** for cross-posting scripts (Medium, Steem)
- GitHub Actions builds the site and publishes it to the `rupakg.github.io` repo (see Deployment)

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
- `/hugo-blog build` — Build the site for production, as a check. It publishes nothing
- `/hugo-blog new-post <slug>` — Create a new blog post from archetype
- `/hugo-blog new-glossary <slug>` — Create a new glossary entry
- `/hugo-blog crosspost <path>` — Cross-post to Medium (e.g. `/hugo-blog crosspost posts/my-post.md`)
- `/hugo-blog stop` — Stop the running blog container

### Via Docker directly

- `docker run -p 1313:1313 -v $(pwd):/site blog` — Start Hugo dev server at localhost:1313 (the image's default CMD includes `-D --buildFuture`, so drafts and future-dated posts render)
- `docker run --rm -v $(pwd):/site blog hugo` — Build the site for production into `public/` (ignored by git)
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

- `.github/workflows/deploy.yml` — Build and publish workflow
- `config.toml` — Hugo site configuration (theme, menus, social links, analytics)
- `.env` — Required for cross-posting (Medium/Steem credentials); see `.env.example`

## Deployment

Merging a PR into `master` publishes the site. Nothing is published from a local machine.

`.github/workflows/deploy.yml` builds with the repo's `Dockerfile` and commits the output to `rupakg/rupakg.github.io`, which GitHub Pages serves at `rupakganguly.com`:

| Trigger | What happens |
|---|---|
| Pull request into `master` or `redesign` | Build, and list what would change on the site. No secrets |
| Push to `master` | Build and publish |
| Manual run (Actions tab, `master`) | Build and publish |
| Daily, 23:00 UTC | Build, and publish if the result differs from the live site: a post whose date has arrived, or a publish that failed |

- **Never hide a Hugo failure.** A failed Hugo 0.48 build still writes part of the site, sometimes all of it. `scripts/build-site.sh` passes the failure on; do not add `continue-on-error`, `|| true` or anything else that lets a later step run.
- **The publish mirrors the build** (`scripts/publish-site.sh`): files the build no longer produces are deleted. Never edit `rupakg.github.io` by hand.
- **Deletion guard:** a publish that would delete more than 5 pages stops and lists them. If it is intended, run the workflow by hand with "allow deletions".
- **Builds must be repeatable,** or the daily run publishes for nothing. Hugo 0.48 orders ties at random in places; `_default/sitemap.xml` sorts by URL for that reason.
- **Failed run:** the live site is unchanged. Fix, then merge or re-run.
- **Rollback:** revert the PR in this repo; the revert publishes.
- **Daily run:** GitHub may start it late, and turns it off after 60 days without repo activity (re-enable it in the Actions tab).
- Publishing needs the repo secret `PAGES_DEPLOY_KEY`: the private half of a deploy key with write access on `rupakg.github.io`.
- Stylesheets and scripts get a `?v=` version from `partials/asset-url.html`. Use it for any new one.
- The favicons, web manifest and the Pages repo's `README.md` are in `static/`.

### Future-dated posts in dev mode

The Docker image's dev server (`hugo server -D --buildFuture`) always renders drafts and future-dated posts, so a post scheduled ahead of today's date is still visible and testable at `localhost:1313` immediately after creation — no flag juggling needed. Production builds (no `-D`/`--buildFuture`) exclude future-dated posts until their `date` arrives; the daily run then publishes them.

### Docker volume mounts (important)

All `docker run` commands that read or write source files (`dev`, `build`, `new-post`, `new-glossary`) must mount the repo root with `-v $(pwd):/site`. Without it, Hugo operates on the content baked into the image at `docker build` time, not your host edits — new posts silently 404 and don't appear in the index, and production builds silently omit them, even though the command appears to succeed.

## Testing

No automated tests are configured.
