#!/bin/bash
#
# DeployHugo2Web
#
# Author: Manel Guerra
# Created: October 2025
# LastMod: September 2026
#
# The following script is to help automate building and then generation of an Hugo site 
# and deployment via rsync. It also pushes commits to github if you have a project there.
# 
# This script needs executions privileges:
#
#   $ chmod +x dh2w.sh
#
# Usage (from base site folder):
#
#   $ dh2w.sh [ -h | -gh (-m \"message\") ]
#
#   -h shows help
#   -gh push commits to github
#   -m "message" push with specific "message" to github
#
# Idea taken from https://gohugo.io/host-and-deploy/deploy-with-rsync/
#
###

set -euo pipefail

# defining variables

USER=user_name_of_host
HOST=host_to_deploy
DIR_SOURCE=local_dir_of_content # do not add final /
DIR_TARGET=remote_dir_to_deploy
RSYNC_ARGS=(-avz --delete) # setting rsync default args
EXCLUDE_DIRS=() #space-separated list of dirs to avoid deleting. Example: (dir1 dir2)
flag_add_comment=""

echo
echo "DeployHugo2Web -dh2w-"
echo "---------------------"
echo

# test correct number of parameters

if test $# -gt 0; then
  if test $# -eq 1; then
    if test $1 = "-h"; then
      echo "dh2w - Script for uploading and publishing a Hugo generated site, also upgrading to github"
      echo "Usage:"
      echo "   dh2w.sh -h"
      echo "   dh2w.sh -gh" 
      echo "   dh2w.sh -gh -m \"message to commit\""
      echo "Parameters:"
      echo "   -h  : shows this help."
      echo "   -gh : push commits to github".
      echo "   -m  : message to commit to github."
      echo "         If no message is given there's a default text."
      echo "         Parameter -m goes always with -gh."
      echo
      exit 1
    else
      if test ! $1 = "-gh"; then
        echo "Wrong parameters."
        echo "Usage: dh2w.sh [ -h | -gh (-m \"message\") ]"
        echo
        exit 1
      fi
    fi
  fi

  if test $# -ge 4; then
    echo "Wrong parameters."
    echo "Usage: dh2w.sh [ -h | -gh (-m \"message\") ]"
    echo
    exit 1
  else
    if test $# -eq 2; then
      flag_add_comment="$2"
    fi 
 
    # test correct parameters
    if [ "$1" = "-gh" ] && ( [ "$flag_add_comment" = "-m" ] || [ "$flag_add_comment" = "" ] )
    then
      # change to content folder in order to push git, back to base site folder
      echo "----- Commit and push of changes to Github"
      echo "----- Note: if there are no changes to commit on Github, run again without -gh"

      cd content
      git add .
      git status
      
      if test "$flag_add_comment" == "-m"; then
        git commit -m "$3"
      else
        git commit -m "updating post and pages with dh2w"
      fi
      git push
      cd ..
    else
      echo "Wrong parameters."
      echo "Usage: dh2w.sh [ -h | -gh (-m \"message\") ]"
      exit 1
    fi
  fi
else
  echo "----- No update on github. Proceed to generate and deploy site."
fi

# building your minified site, with no old content

echo
echo "----- Generating static files with Hugo"

hugo --minify --cleanDestinationDir

# syncs the site deleting old content except --exclude (dependances with off-building uploads -> manual folders, external docs, i.e.)
# use as many --exclude options as you need, one for every folder (local or remote) to avoid

echo "----- Uploading and publishing site on server"
# Add excludes only if list (EXCLUDE_DIRS) is not void
for dir in "${EXCLUDE_DIRS[@]+"${EXCLUDE_DIRS[@]}"}"; do
    RSYNC_ARGS+=(--exclude="$dir")
done
# Execute rsync
rsync "${RSYNC_ARGS[@]}" ${DIR_SOURCE}/ ${USER}@${HOST}:~/${DIR_TARGET}

echo "----- Finished uploading"
echo

