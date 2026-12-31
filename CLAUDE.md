# CLAUDE.md

## Project Overview

Personal blog for https://rupakganguly.com — a Hugo static site deployed to GitHub Pages.

## Tech Stack

- **Hugo** 0.173.2 (version set in the `Dockerfile`) static site generator with the **rupakg-blog** theme (in this repo, at `themes/rupakg-blog/`)
- **Node.js** for cross-posting scripts (Medium)
- GitHub Actions builds the site and publishes it to the `rupakg.github.io` repo (see Deployment)

## Git workflow

- Never commit or push directly to `master`. Every change goes on a branch and reaches `master` through a PR.
- `/hugo-blog new-post` always creates a branch (`post/<slug>`, from `origin/master`) before it creates the post.

## Docker

All commands must be run inside the Docker container. Build the image first, and again after the `Dockerfile` changes:

```
docker build -t blog .
```

## Commands

Prefer using the `/hugo-blog` Claude skill for all executions. The skill wraps each command in Docker automatically.

### Via `/hugo-blog` skill

- `/hugo-blog dev` — Start Hugo dev server at localhost:1313 (includes drafts and future-dated posts)
- `/hugo-blog preview` — Serve `master` as pushed to GitHub at localhost:1313 for testing
- `/hugo-blog preview <PR number or branch>` — Same, for a PR before it is merged (e.g. `/hugo-blog preview 15`)
- `/hugo-blog build` — Build the site for production, as a check. It publishes nothing
- `/hugo-blog new-post <slug>` — Create a new blog post from archetype
- `/hugo-blog new-glossary <slug>` — Create a new glossary entry
- `/hugo-blog ready [path]` — Check a post or glossary entry before deploying it: typos, description, tags, links, structure; also the Hugo version
- `/hugo-blog crosspost <path> [dry]` — Cross-post to Medium as a draft (e.g. `/hugo-blog crosspost posts/my-post.md dry`)
- `/hugo-blog stop` — Stop the dev server and the preview

### Via Docker directly

- `docker run -p 1313:1313 -v $(pwd):/site blog` — Start Hugo dev server at localhost:1313 (the image's default CMD includes `-D --buildFuture`, so drafts and future-dated posts render)
- `docker run --rm -v $(pwd):/site blog hugo` — Build the site for production into `public/` (ignored by git)
- `docker run --rm -v $(pwd):/site blog hugo new posts/my-post.md` — Create a new blog post from archetype
- `docker run --rm -v $(pwd):/site blog hugo new glossary/my-glossary.md` — Create a new glossary entry
- `docker run --rm -v $(pwd)/content:/site/content blog npm run crosspost -- medium --path="posts/my-post.md"` — Cross-post to Medium (add `dry` before `--path` for dry run)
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
- Images go in `static/img/`. In Markdown, link them as `![alt](/img/name.png)`: PNG and JPEG images are then served as WebP, at 750px and 1500px wide, and a wrong path fails the build. SVGs, remote images, raw `<img>` and the `fig` shortcode are not converted
- Custom shortcodes: `{{<note>}}`, `{{<warning>}}`, `{{<fig src="" caption="" alt="">}}`, `{{<kbd>}}`, `{{<menu>}}`
- Callouts: `> [!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]` or `[!CAUTION]` as the first line of a quote, optionally followed by a title
- See `archetypes/default.md` and `archetypes/glossary.md` for post templates

## Layout & Templates

- `themes/rupakg-blog/layouts/_default/baseof.html` — Base page template
- `themes/rupakg-blog/layouts/partials/` — Reusable components (top bar, footer, comments, etc.)
- `themes/rupakg-blog/layouts/shortcodes/` — Custom Hugo shortcodes
- `themes/rupakg-blog/layouts/partials/icons/` — Inline SVG icons (Font Awesome Free), used as `{{ partial "icons/github.html" . }}`
- `themes/rupakg-blog/layouts/_default/_markup/` — Render hooks (headings get a `#` link, tables get a scrolling box, images become WebP, `> [!TIP]` quotes become callouts)
- `themes/rupakg-blog/assets/` — Theme CSS and JavaScript, minified and fingerprinted by Hugo
- `themes/rupakg-blog/static/` — Theme fonts and images, copied as they are

Colors are tokens in `assets/css/site.css`, with a light and a dark value (`light-dark()`). Add new colors there, not inline. The light/dark switch in the top bar is `assets/js/theme.js`.

The top bar is `partials/topbar.html`, the footer `partials/site-footer.html`, and what they contain is in `partials/site/`. `params.search` in `config.toml` shows the search field (search itself is not built). The bar stays on screen; anything else that sticks or scrolls into view must allow for `--bar-height`.

Files in a root-level `layouts/`, `assets/` or `static/` override the theme, so keep theme files in the theme. Post images (`static/img/`) and `static/CNAME` stay at the root.

## Hugo settings the site depends on

In `config.toml`; without them the build succeeds but the site is wrong:

- `markup.goldmark.renderer.unsafe`: keeps the HTML embedded in posts.
- `markup.goldmark.parser.autoHeadingIDType = "blackfriday"`: keeps heading anchors, so shared `#section` links work.
- `markup.highlight.noClasses = false`: code gets classes, which `site.css` colors for light and dark. Without it Hugo writes one fixed theme inline.
- `related.threshold = 50`: the related articles shown under posts.
- `module.mounts`: reads `static/img` as assets too, so images can be resized. The originals stay published at their own URLs.

- `outputs.home`: `llms` writes `/llms.txt` from the theme's `layouts/index.llms.txt`. The list replaces Hugo's defaults, so it keeps `html` and `rss`.

On the home page use `.Site.RegularPages` for posts; `.Data.Pages` does not include them all.

Tag and category pages:

- Show a title with `partial "title.html"`, not `.Title`: it shows a term's hyphens as spaces. `partials/header/social.html` does the same for the social tags.
- `_default/rss.xml` is a copy of Hugo 0.173.2's template, changed for those titles and for `lastBuildDate`. Compare it with Hugo's after an upgrade.
- The `lastmod` of `/tags/` and `/categories/` (sitemap and feeds) moves only when a new tag or category appears, to the `date` of the first post using it (`partials/lastmod.html`). Until then it is the date in `content/tags/_index.md` and `content/categories/_index.md`. A new term added to a post dated before 2026-12-25 does not move it.

## Configuration

- `.github/workflows/deploy.yml` — Build and publish workflow
- `config.toml` — Hugo site configuration (theme, menus, social links, analytics)
- `.env` — Required for cross-posting (Medium credentials); see `.env.example`

## Deployment

Merging a PR into `master` publishes the site. Nothing is published from a local machine.

`.github/workflows/deploy.yml` builds with the repo's `Dockerfile` and commits the output to `rupakg/rupakg.github.io`, which GitHub Pages serves at `rupakganguly.com`:

| Trigger | What happens |
|---|---|
| Pull request into `master` | Build, and list what would change on the site. No secrets |
| Push to `master` | Build and publish |
| Manual run (Actions tab, `master`) | Build and publish |
| Daily, 23:00 UTC | Build, and publish if the result differs from the live site: a post whose date has arrived, or a publish that failed |

- **Never hide a Hugo failure.** A failed build can still write part of the site. `scripts/build-site.sh` treats warnings as failures (`--panicOnWarning`), also fails if the home page lists no posts or `page/2` is missing, and passes the failure on; do not add `continue-on-error`, `|| true` or anything else that lets a later step run.
- **The publish mirrors the build** (`scripts/publish-site.sh`): files the build no longer produces are deleted. Never edit `rupakg.github.io` by hand.
- **Deletion guard:** a publish that would delete more than 5 pages stops and lists them. If it is intended, run the workflow by hand with "allow deletions".
- **Builds must be repeatable,** or the daily run publishes for nothing. A tag or category spelled two ways (`DevOps`, `devops`) gets a display name picked at random: fix it with an `_index.md` that sets the title, as in `content/tags/dockercon/`. After changing tags or categories, build about 20 times and compare.
- **A green build does not mean a correct site.** After a Hugo upgrade, compare the output with the old build.
- **Failed run:** the live site is unchanged. Fix, then merge or re-run.
- **Rollback:** revert the PR in this repo; the revert publishes.
- **Daily run:** GitHub may start it late, and turns it off after 60 days without repo activity (re-enable it in the Actions tab).
- Publishing needs the repo secret `PAGES_DEPLOY_KEY`: the private half of a deploy key with write access on `rupakg.github.io`.
- Stylesheets and scripts go in the theme's `assets/` and are linked through `partials/asset-url.html`, which minifies them and puts a content hash in the file name. Use it for any new one. CSS stays under `css/`: it points to `../fonts/` and `../img/` in `static/`.
- The favicons, web manifest and the Pages repo's `README.md` are in `static/`.

### Future-dated posts in dev mode

The Docker image's dev server (`hugo server -D --buildFuture`) always renders drafts and future-dated posts, so a post scheduled ahead of today's date is still visible and testable at `localhost:1313` immediately after creation — no flag juggling needed. Production builds (no `-D`/`--buildFuture`) exclude future-dated posts until their `date` arrives; the daily run then publishes them.

### Docker volume mounts (important)

All `docker run` commands that read or write source files (`dev`, `build`, `new-post`, `new-glossary`) must mount the repo root with `-v $(pwd):/site`. Without it, Hugo operates on the content baked into the image at `docker build` time, not your host edits — new posts silently 404 and don't appear in the index, and production builds silently omit them, even though the command appears to succeed.

## Post checks

`.github/workflows/post-checks.yml` checks the posts and glossary entries a PR adds or changes, with `.claude/skills/hugo-blog/scripts/check-posts.sh` (run it locally the same way). A missing description or a broken internal link fails the PR; the rest, including dead external links, only warns.

## Testing

No automated tests are configured.
