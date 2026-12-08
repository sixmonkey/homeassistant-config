#!/bin/bash
set -euo pipefail

cd /homeassistant

# Don't deploy if anything was changed locally on the HA
if [ -n "$(git status --porcelain)" ]; then
  echo "Local changes on the HA, aborting:"
  git status --short
  exit 1
fi

git pull --ff-only

if ha core check; then
  echo "Config OK"
  [ "${1:-}" = "--restart" ] && ha core restart || echo "No restart (reload template entities in HA if needed)"
else
  echo "Config check failed, no restart. Roll back with: git reset --hard HEAD@{1}"
  exit 1
fi
