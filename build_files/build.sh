#!/bin/bash
# Rival OS build: copies system files, then runs every module in mods/ in order.
set -euo pipefail
cp -a /ctx/system_files/. /
mkdir -p /usr/share/rival-os/source
cp -a /ctx/Containerfile /ctx/build_files /ctx/system_files /ctx/disk_config /ctx/creator.enc /usr/share/rival-os/source/
cp /ctx/creator.enc /usr/share/rival-os/creator.enc
echo "$BASE" > /usr/share/rival-os/base
for m in /ctx/build_files/mods/*.sh; do
  echo "=============== Rival OS module: $(basename "$m") ==============="
  bash -euxo pipefail "$m"
done
