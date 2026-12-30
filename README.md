# rupakganguly.com

Source for site and blog, based on Hugo.

## Create Posts

```
$ hugo new posts/hello-word.md
```

**Note**: Add any static files i.e. html, css, js, images etc. to the static folder. These files will be copied 'as-is' to the destination folder.

## Create Glossary Posts

```
$ hugo new glossary/my-glossary.md
```

## Writing features

### Front matter

Posts and glossary entries start with YAML front matter. `hugo new` fills it in from `archetypes/`.

| Field | What it does |
|---|---|
| `title`, `description` | Page title, and the description used by search engines and social cards |
| `date`, `lastmod` | Publish date and last change. A future `date` is published on that day |
| `keywords`, `tags`, `categories` | Lists. `keywords` and `tags` also choose the related posts |
| `layout`, `type` | `post` or `glossary`, as set by the archetype |
| `subtitle` | Optional line under the title |
| `draft: true` | Shown by the dev server and preview, never published |
| `showcomments: false` | No comments on this page |
| `showpagemeta: false` | No date, reading time or tags on this page |
| `canonical: {link: "https://..."}` | Canonical URL, for a post first published elsewhere |

Put `<!--more-->` where the summary ends. On a glossary entry, the text above it is shown as the definition.

### Callouts

Start a quote with `[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]` or `[!CAUTION]`. A title after the marker replaces the default one.

```markdown
> [!TIP] Shortcut
> Text of the tip. **Markdown** and [links](/about/) work here.
```

A quote without a marker stays an ordinary quote.

### Headings

- Every Markdown heading gets a `#` link to itself. It shows on hover, and always on touch screens.
- A page with three or more `##` or `###` headings gets an "On this page" table of contents.
- Changing a heading's text changes its `#section` link.

### Images

Put images in `static/img/` and link them from the root:

```markdown
![What the image shows](/img/name.png)
```

PNG and JPEG images linked this way are served as WebP, at up to 750px and 1500px wide. A wrong path fails the build. SVGs, remote images, raw `<img>` tags and the `fig` shortcode are not converted.

### Code, tables and other Markdown

- Fenced code blocks are highlighted when the site is built. Name the language after the opening fence; without one the block is plain. `{hl_lines=[2,"4-5"]}` after the language picks out lines.
- Wide code blocks and tables scroll in their own box.
- Emoji codes such as `:smile:` work.
- HTML inside Markdown is kept.
- Links to other sites open in a new tab.

### Shortcodes

| Shortcode | Usage |
|---|---|
| `fig` | `{{< fig src="/img/name.png" alt="Description" caption="Caption" >}}` A numbered figure |
| `note` | `{{< note "Title" >}}Text{{< /note >}}` A note box |
| `warning` | `{{< warning "Title" >}}Text{{< /warning >}}` A warning box |
| `kbd` | `{{< kbd "Ctrl+C" >}}` A keyboard key |
| `menu` | `{{< menu "File > Save" >}}` A menu path |

- `fig` also takes `class`, `width`, `align`, `link`, `target`, `rel`, `attr` (credit) and `attrlink`.
- Markdown inside `note` and `warning` is not processed. Use a callout in new posts.

### Talks and webinars

These pages are lists built from [data/lists/talks.json](data/lists/talks.json) and [data/lists/webinars.json](data/lists/webinars.json), newest first by `date_aired`. Add an entry by copying an existing one. A talk's `page_url` is its title link and its "Slides" link.

### Added automatically

Reading time, related posts, previous and next links, comments (Disqus), the newsletter sign-up, RSS feeds, a sitemap, [llms.txt](https://rupakganguly.com/llms.txt) (the posts, glossary, talks and webinars with their descriptions, for AI tools), and a light or dark theme that follows the system, with a switch.

## Test

```
$ npm run dev
```

## Publish

Merge a PR into `master`. GitHub Actions ([deploy.yml](.github/workflows/deploy.yml)) builds the site and publishes it to [rupakg.github.io](https://github.com/rupakg/rupakg.github.io), which GitHub Pages serves at [rupakganguly.com](https://rupakganguly.com).

- A pull request is only built, and the run lists what would change on the site.
- A post dated in the future is published by the daily run (23:00 UTC) once its date has arrived. The same run retries a publish that failed.
- A publish that would delete more than 5 pages stops. If that is intended, run the workflow by hand with "allow deletions".
- To roll back, revert the PR. Do not edit `rupakg.github.io` by hand; the next publish overwrites it.

## Run with Docker

Build the Docker image (again after the `Dockerfile` changes, for example a new Hugo version):

```
$ docker build -t blog .
```

Run the container:

```
$ docker run -p 1313:1313 blog
```

The site will be available at `http://localhost:1313/`.

To build the site for production inside the container:

```
$ docker run --rm -v $(pwd):/site blog hugo
```

## Run with Blog Skill Commands

The `/hugo-blog` Claude skill wraps all common operations in Docker automatically. Use it inside Claude Code instead of running Docker commands manually.

### Start the dev server

```
/hugo-blog dev
```

The site will be available at `http://localhost:1313/`. Local `content/` and `static/` directories are mounted so edits live-reload without rebuilding the image.

### Stop the dev server

```
/hugo-blog stop
```

### Create a new post

```
/hugo-blog new-post my-post-slug
```

Creates `content/posts/my-post-slug.md` from the default archetype.

### Create a new glossary entry

```
/hugo-blog new-glossary my-glossary-slug
```

### Build for production

```
/hugo-blog build
```

Builds into `public/` as a check. It publishes nothing.

### Cross-post to Medium

```
/hugo-blog crosspost posts/my-post.md
```

### Notes

- **Image files**: Always verify that image files saved as `.png` are actually PNG data (`file image.png`). JPEG data with a `.png` extension will appear broken in the browser. Rename to `.jpg` and update the markdown reference if needed.

## Resources

- [Host on GitHub](https://gohugo.io/hosting-and-deployment/hosting-on-github/)
- [Custom domain for your GitHub Pages site](https://help.github.com/en/articles/adding-or-removing-a-custom-domain-for-your-github-pages-site)
- [Securing your GitHub Pages site with HTTPS](https://help.github.com/en/articles/securing-your-github-pages-site-with-https)
