#!/bin/bash
#
# DeployHugo2Web
#
# Author: Manel Guerra
# Date: October 2025
#
# The following script is to help automate building and then generation of an Hugo site 
# and deployment via rsync. It also pushes commits to github if you have a project there.
# 
# This script needs executions privileges:
#
# 	$ chmod +x dh2w.sh
#
# Usage (from base site folder):
#
#   $ dh2w.sh [-gh]
#
#   -gh push commits to github
#
# Idea taken from https://gohugo.io/host-and-deploy/deploy-with-rsync/
#
########################

# defining variables

USER=user_name_of_host
HOST=host_to_deploy
DIR_SOURCE=local_dir_of_content # do not add final /
DIR_TARGET=remote_dir_to_deploy

echo
echo DeployHugo2Web (dh2w)
echo ---------------------

# more than 1 parameter?
if test $# -ge 2
then 
  echo Too many parameters.
  echo Usage: dh2w.sh [-gh]
else
  # just one parameter?
  if test $# -eq 1
  then
    # is it correct?
    if test $1 = -gh
    then
      # change to content folder in order to push git, back to base site folder
      echo ----- Commit and push of changes to Github
      cd content
      git add .
      git status
      git commit -m "updating post and pages with dh2w"
      git push
      cd ..
    else
      echo Wrong parameter.
      echo Usage: dh2w.sh [-gh]
      echo
      exit 1
    fi
  fi  

  echo ----- Uploading and publishing site on server
  # building your minified site, with no old content
  hugo --minify --cleanDestinationDir

  # syncs the site deleting old content except --exclude (dependances with off-building uploads -> manual folders, external docs, i.e.)
  # use as many --exclude options as you need, one for every folder (local or remote) to avoid
  rsync -avz --delete --exclude='lector' ${DIR_SOURCE}/ ${USER}@${HOST}:~/${DIR_TARGET} 

  echo ----- Finished uploading
fi

echo

