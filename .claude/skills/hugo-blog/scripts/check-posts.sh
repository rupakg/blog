#!/usr/bin/env bash
# Check posts and glossary entries before they are deployed. Needs Docker.
#
#   check-posts.sh                     the files that differ from origin/master
#   check-posts.sh content/posts/x.md  the files named
#
# BASE_REF sets what to compare with (default origin/master).
# Exits 1 if a check fails or could not run. Warnings do not fail.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
base=${BASE_REF:-origin/master}

files=()
if [ "$#" -gt 0 ]; then
  files=("$@")
else
  # Committed, uncommitted and new files. A failure here must not look like "nothing to check".
  from=$(git merge-base "$base" HEAD)
  list=$(git -c core.quotePath=false diff --name-only --diff-filter=d "$from" -- content/posts content/glossary
    git -c core.quotePath=false ls-files --others --exclude-standard -- content/posts content/glossary)
  while IFS= read -r f; do
    case $f in
      */_index.md) ;;
      *.md) files+=("$f") ;;
    esac
  done <<<"$list"
fi
if [ "${#files[@]}" -eq 0 ]; then
  echo "check-posts: no posts or glossary entries to check"
  exit 0
fi

# List what a build with drafts produces, to check internal links against. The
# list is made inside the container, so that file names keep their case.
mkdir -p .tmp/post-check
docker build -q -t blog . >/dev/null
docker run --rm -v "$(pwd):/site" blog sh -c '
  hugo -D --buildFuture --noBuildLock -d /tmp/out >/tmp/log 2>&1 || { cat /tmp/log; exit 1; }
  cd /tmp/out && find . > /site/.tmp/post-check/built.txt' ||
  { echo "check-posts: the site does not build, so nothing was checked" >&2; exit 1; }

docker run --rm -e GITHUB_ACTIONS -v "$(pwd):/site:ro" -w /site python:3.13-alpine sh -c '
  pip install -q --root-user-action=ignore --disable-pip-version-check codespell==2.4.1 pyyaml==6.0.2 &&
  exec python .claude/skills/hugo-blog/scripts/check_posts.py .tmp/post-check/built.txt "$@"' _ "${files[@]}"
