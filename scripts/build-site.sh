#!/usr/bin/env bash
# Build the production site into a new or empty folder, using the "blog" Docker image.
#
#   docker build -t blog .
#   scripts/build-site.sh <output folder>
#
# Hugo warnings fail the build. A failed build can still leave part of the site in
# the output folder, so any failure must stop the caller. Never ignore the exit code of this script.
set -euo pipefail

out=${1:?usage: build-site.sh <output folder>}
src=$(cd "$(dirname "$0")/.." && pwd)

mkdir -p "$out"
out=$(cd "$out" && pwd)
if [ -n "$(ls -A "$out")" ]; then
  echo "build-site: $out is not empty" >&2
  exit 1
fi

log=$(mktemp)
trap 'rm -f "$log"' EXIT

status=0
docker run --rm -v "$src:/site" -v "$out:/out" blog hugo -d /out --panicOnWarning >"$log" 2>&1 || status=$?
cat "$log"

if [ "$status" -ne 0 ]; then
  echo "build-site: Hugo failed (exit $status)" >&2
  exit "$status"
fi
# In case Hugo logs an error and still exits 0.
if grep -q 'ERROR' "$log"; then
  echo "build-site: Hugo logged an error" >&2
  exit 1
fi
# A build can succeed with no posts on the home page. The publish guard would not
# stop that: it removes too few pages.
if ! grep -q 'tile__title' "$out/index.html"; then
  echo "build-site: the home page lists no posts" >&2
  exit 1
fi
if [ ! -f "$out/page/2/index.html" ]; then
  echo "build-site: page/2/index.html is missing" >&2
  exit 1
fi
