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
