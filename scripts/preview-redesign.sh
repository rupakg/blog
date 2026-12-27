#!/usr/bin/env bash
# Serve what is merged into origin/redesign at http://localhost:1313 for user testing.
# It serves a snapshot, so the current checkout and public/ are not touched.
# Run it again after another merge to pick up the changes.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
root=$(pwd)
snapshot="$root/.tmp/preview-redesign"
name=blog-preview

git fetch --quiet origin redesign

docker image inspect blog >/dev/null 2>&1 || docker build -t blog .

# Replace an earlier preview, then take a fresh snapshot.
docker rm -f "$name" >/dev/null 2>&1 || true
rm -rf "$snapshot"
mkdir -p "$snapshot"
git archive origin/redesign | tar -x -C "$snapshot"

# git archive leaves submodules empty, so lend the snapshot the local theme
# for as long as redesign still uses it.
theme=()
if git ls-tree origin/redesign themes/hyde-hyde | grep -q .; then
  [ -n "$(ls -A themes/hyde-hyde 2>/dev/null)" ] || git submodule update --init themes/hyde-hyde
  theme=(-v "$root/themes/hyde-hyde:/site/themes/hyde-hyde:ro")
fi

docker run -d --name "$name" -p 1313:1313 -v "$snapshot:/site" ${theme[@]+"${theme[@]}"} blog >/dev/null

for _ in $(seq 30); do
  if curl -fs -o /dev/null http://localhost:1313/; then
    echo "Preview running at http://localhost:1313"
    echo "Serving origin/redesign: $(git log -1 --format='%h %s' origin/redesign)"
    if command -v gh >/dev/null; then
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
