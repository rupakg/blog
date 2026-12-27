#!/usr/bin/env bash
# Serve the redesign at http://localhost:1313 for user testing.
#
#   preview-redesign.sh           what is merged into origin/redesign
#   preview-redesign.sh 4         pull request #4, before it is merged
#   preview-redesign.sh <branch>  a branch pushed to origin
#
# It serves a snapshot of what is pushed to origin, so the current checkout and
# public/ are not touched. Run it again to pick up new commits.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
root=$(pwd)
snapshot="$root/.tmp/preview-redesign"
name=blog-preview

target=${1:-redesign}
target=${target#\#}
git fetch --quiet origin redesign
if [[ $target =~ ^[0-9]+$ ]]; then
  label="PR #$target"
  git fetch --quiet origin "pull/$target/head"
else
  label="origin/$target"
  git fetch --quiet origin "$target"
fi
commit=$(git rev-parse FETCH_HEAD)

docker image inspect blog >/dev/null 2>&1 || docker build -t blog .

# Replace an earlier preview, then take a fresh snapshot.
docker rm -f "$name" >/dev/null 2>&1 || true
# Docker can be slow to release a mounted folder after the container is gone.
rm -rf "$snapshot" 2>/dev/null || { sleep 3; rm -rf "$snapshot"; }
mkdir -p "$snapshot"
git archive "$commit" | tar -x -C "$snapshot"

# git archive leaves submodules empty, so lend the snapshot the local theme
# for as long as that version still uses it.
theme=()
if git ls-tree "$commit" themes/hyde-hyde | grep -q .; then
  [ -n "$(ls -A themes/hyde-hyde 2>/dev/null)" ] || git submodule update --init themes/hyde-hyde
  theme=(-v "$root/themes/hyde-hyde:/site/themes/hyde-hyde:ro")
fi

docker run -d --name "$name" -p 1313:1313 -v "$snapshot:/site" ${theme[@]+"${theme[@]}"} blog >/dev/null

for _ in $(seq 30); do
  if curl -fs -o /dev/null http://localhost:1313/; then
    echo "Preview running at http://localhost:1313"
    echo "Serving $label: $(git log -1 --format='%h %s' "$commit")"
    if [ "$target" != redesign ]; then
      git merge-base --is-ancestor origin/redesign "$commit" ||
        echo "Note: it does not include the latest redesign, so merging it may look different."
    elif command -v gh >/dev/null; then
      echo "PRs into redesign that are not merged, so not in this preview:"
      gh pr list --base redesign --state open || true
    fi
    echo "Stop it with: docker stop $name"
    exit 0
  fi
  sleep 1
done

echo "The preview did not start. Container log:" >&2
docker logs "$name" >&2
exit 1
