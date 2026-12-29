#!/usr/bin/env bash
# Serve the site at http://localhost:1313 for user testing.
#
#   preview.sh           what is merged into origin/master
#   preview.sh 15        pull request #15, before it is merged
#   preview.sh <branch>  a branch pushed to origin
#
# Drafts and future-dated posts are shown, unlike on the live site.
# It serves a snapshot of what is pushed to origin, so the current checkout and
# public/ are not touched. Run it again to pick up new commits.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
root=$(pwd)
snapshot="$root/.tmp/preview"
name=blog-preview

target=${1:-master}
target=${target#\#}
git fetch --quiet origin master
if [[ $target =~ ^[0-9]+$ ]]; then
  label="PR #$target"
  git fetch --quiet origin "pull/$target/head"
else
  label="origin/$target"
  git fetch --quiet origin "$target"
fi
commit=$(git rev-parse FETCH_HEAD)

# Always build, so an image with an older Hugo is not reused. Cached, so cheap.
docker build -q -t blog . >/dev/null

# Replace an earlier preview, then take a fresh snapshot.
docker rm -f "$name" >/dev/null 2>&1 || true
# Docker can be slow to release a mounted folder after the container is gone.
rm -rf "$snapshot" 2>/dev/null || { sleep 3; rm -rf "$snapshot"; }
mkdir -p "$snapshot"
git archive "$commit" | tar -x -C "$snapshot"

docker run -d --name "$name" -p 1313:1313 -v "$snapshot:/site" blog >/dev/null

for _ in $(seq 30); do
  if curl -fs -o /dev/null http://localhost:1313/; then
    echo "Preview running at http://localhost:1313"
    echo "Serving $label: $(git log -1 --format='%h %s' "$commit")"
    if [ "$target" != master ]; then
      git merge-base --is-ancestor origin/master "$commit" ||
        echo "Note: it does not include the latest master, so merging it may look different."
    elif command -v gh >/dev/null; then
      echo "PRs into master that are not merged, so not in this preview:"
      gh pr list --base master --state open || true
    fi
    echo "Stop it with: docker stop $name"
    exit 0
  fi
  sleep 1
done

echo "The preview did not start. Container log:" >&2
docker logs "$name" >&2
exit 1
