---
name: hugo-blog
description: Run blog commands inside the Docker container
allowed-tools: Bash
argument-hint: <dev|preview [PR|branch]|build|deploy|new-post|new-glossary|crosspost|stop> [args]
---

Run the requested blog command inside the Docker container. The Docker image must be named `blog`. If unsure whether the image exists, build it first with `docker build -t blog .`.

Based on the first argument in `$ARGUMENTS`, run the appropriate command:

- **dev**: `docker run -p 1313:1313 -v $(pwd):/site blog` — Start the Hugo dev server (volume mount required so it serves live content from the host and picks up edits). The image's CMD runs `hugo server -D --buildFuture`, so drafts and future-dated posts are always visible for local testing — no extra flags needed.
- **preview**: `bash scripts/preview-redesign.sh $1` — Serve the redesign at localhost:1313 for user testing, without changing the current checkout. With no second argument it serves what is merged into `origin/redesign`. With a PR number (e.g. `preview 4`) or a branch name it serves that, so a phase can be tested before merging. Only pushed commits are served. Report what it serves, and any unmerged PRs or warnings it prints. Run it again after new commits or a merge.
- **build**: `docker run --rm -v $(pwd):/site -v $(pwd)/public:/site/public blog hugo -t rupakg-blog` — Build the site for production (mount the full repo, not just `public/`, or Hugo builds from the stale content baked into the image)
- **deploy**: Before running, sync the `public/` submodule to the latest remote state (`cd public && git fetch origin && git reset --hard origin/master && cd ..`) — it stays in detached HEAD and a stale local base causes merge conflicts or a rejected push. Then run `bash scripts/deploy.sh` (run `/hugo-blog build` first). After it succeeds, also commit and push the parent repo: the updated `public` submodule pointer plus any new content/static files.
- **new-post**: `docker run --rm -v $(pwd):/site blog hugo new posts/$1.md` — Create a new blog post (second argument is the post slug; volume mount required so the new file is written to the host repo)
- **new-glossary**: `docker run --rm -v $(pwd):/site blog hugo new glossary/$1.md` — Create a new glossary entry (second argument is the glossary slug; volume mount required so the new file is written to the host repo)
- **crosspost**: `docker run --rm blog npm run crosspost -- medium --path="$1"` — Cross-post to Medium (second argument is the content path, e.g. `posts/my-post.md`)
- **stop**: `docker stop $(docker ps -q --filter ancestor=blog)` — Stop the running blog container

If no arguments are provided, list the available subcommands.
