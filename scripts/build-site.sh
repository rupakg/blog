#!/usr/bin/env bash
# Build the production site into a new or empty folder, using the "blog" Docker image.
#
#   docker build -t blog .
#   scripts/build-site.sh <output folder>
#
# A failed Hugo 0.48 build still writes part of the site, and sometimes all of it,
# so any failure must stop the caller. Never ignore the exit code of this script.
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
docker run --rm -v "$src:/site" -v "$out:/out" blog hugo -d /out >"$log" 2>&1 || status=$?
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
