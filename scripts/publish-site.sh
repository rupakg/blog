#!/usr/bin/env bash
# Make a checkout of the GitHub Pages repo match a build, and commit the result.
# It does not push.
#
#   scripts/publish-site.sh <build folder> <Pages checkout>
#
# Files the build no longer produces are deleted.
#
#   DRY_RUN=true          only list what would change
#   ALLOW_DELETIONS=true  publish even if more than 5 pages would be deleted
#   COMMIT_MESSAGE        message for the commit
#
# In GitHub Actions it sets the step output "changed" to true after a commit.
set -euo pipefail

build=${1:?usage: publish-site.sh <build folder> <Pages checkout>}
pages=${2:?usage: publish-site.sh <build folder> <Pages checkout>}
max_deleted_pages=5

for f in index.html 404.html CNAME; do
  if [ ! -s "$build/$f" ]; then
    echo "publish-site: $build/$f is missing, not publishing" >&2
    exit 1
  fi
done
if [ ! -e "$pages/.git" ]; then
  echo "publish-site: $pages is not a git checkout" >&2
  exit 1
fi

find "$pages" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -R "$build/." "$pages/"
# -f: publish the whole build, whatever any ignore file says.
git -C "$pages" add --all --force

changed=false
report() {
  if [ -n "${GITHUB_OUTPUT:-}" ]; then echo "changed=$changed" >>"$GITHUB_OUTPUT"; fi
}

if git -C "$pages" diff --cached --quiet; then
  echo "The site is up to date."
  report
  exit 0
fi

echo "Files that differ from the published site (A added, M changed, D deleted):"
git -C "$pages" -c core.quotePath=false diff --cached --no-renames --name-status

deleted=$(git -C "$pages" -c core.quotePath=false diff --cached --no-renames --diff-filter=D --name-only)
deleted_pages=$(printf '%s\n' "$deleted" | grep '\.html$' || true)
count=$(printf '%s' "$deleted_pages" | grep -c '' || true)
if [ "$count" -gt "$max_deleted_pages" ]; then
  echo
  echo "This would delete $count pages (limit $max_deleted_pages):"
  echo "$deleted_pages"
  if [ "${DRY_RUN:-}" != true ] && [ "${ALLOW_DELETIONS:-}" != true ]; then
    echo "publish-site: not publishing. If this is intended, run the workflow by hand with \"allow deletions\"." >&2
    exit 1
  fi
fi

if [ "${DRY_RUN:-}" = true ]; then
  echo "Dry run: nothing committed."
  report
  exit 0
fi

git -C "$pages" \
  -c user.name='github-actions[bot]' \
  -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
  commit --quiet --message "${COMMIT_MESSAGE:-Publish site}"
changed=true
report
