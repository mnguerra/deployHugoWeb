#!/bin/bash
#
# DeployHugo2Web
#
# Author: Manel Guerra
# Created: October 2025
# LastMod: June 2026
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
#   $ dh2w.sh [-gh] [-m "message"]
#
#   -gh push commits to github
#   -m "message" push with specific "message" to github
#
# Idea taken from https://gohugo.io/host-and-deploy/deploy-with-rsync/
#
########################

# defining variables

USER=user_name_of_host
HOST=host_to_deploy
DIR_SOURCE=local_dir_of_content # do not add final /
DIR_TARGET=remote_dir_to_deploy
comentari=""

echo
echo DeployHugo2Web -dh2w-
echo ---------------------

# test correct number of parameters

if test $# -gt 0
then
  if test $# -ge 4 -o $# -eq 2
  then 
    echo Wrong parameters.
    echo Usage: dh2w.sh [-gh] [-m \"message\"]
    exit 1
  else
    if test $# -eq 3
    then 
      comentari="$2"
    fi 

    # test correct parameters
    if [ "$1" = "-gh" ] && ( [ "$comentari" = "-m" ] || [ "$comentari" = "" ] )
    then
      # change to content folder in order to push git, back to base site folder
      echo ----- Commit and push of changes to Github
      cd content
      git add .
      git status
      if test "$comentari" = "-m"
      then
        git commit -m "$3"
      else
        git commit -m "updating post and pages with dh2w"
      fi
      git push
      cd ..
    else
      echo Wrong parameters.
      echo Usage: dh2w.sh [-gh] [-m \"message\"]
      echo
      exit 1
    fi
  fi
fi

echo ----- Uploading and publishing site on server
# building your minified site, with no old content
hugo --minify --cleanDestinationDir

# syncs the site deleting old content except --exclude (dependances with off-building uploads -> manual folders, external docs, i.e.)
# use as many --exclude options as you need, one for every folder (local or remote) to avoid
rsync -avz --delete --exclude='lector' ${DIR_SOURCE}/ ${USER}@${HOST}:~/${DIR_TARGET} 

echo ----- Finished uploading

echo

