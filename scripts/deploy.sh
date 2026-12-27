#!/bin/bash

echo -e "\033[0;32mDeploying updates to Github...\033[0m"

# Build the project.
# hugo -t rupakg-blog

echo -e "\033[0;32mAdd public folder contents...\033[0m"
# Go To Public folder
cd ./public
# Add changes to git.
git add -A

echo -e "\033[0;32mCommit changes to public folder...\033[0m"
# Commit changes.
msg="Rebuilding the site `date`"
if [ $# -eq 1 ]
  then msg="$1"
fi
git commit -m "$msg"

echo -e "\033[0;32mPush changes to public folder on Github...\033[0m"
# The public submodule checkout stays in detached HEAD (it's pinned to a
# commit, not a branch), so `git push origin master` would push the stale
# local master branch ref instead of this new commit. Push HEAD explicitly.
git push origin HEAD:master

# Come Back up to the Project Root
cd ..