#!/bin/bash
# Build the Rival OS ISO on your own PC (Linux or WSL2).  Usage: ./make-iso.sh amd|nvidia
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
case "${1:-}" in
  amd|intel) BASE=ghcr.io/ublue-os/bazzite:stable ;;
  nvidia) BASE=ghcr.io/ublue-os/bazzite-nvidia-open:stable ;;
  *) echo "Usage: ./make-iso.sh amd   (AMD or Intel graphics)"; echo "       ./make-iso.sh nvidia (GTX 16 series or newer)"; exit 1 ;;
esac
command -v podman >/dev/null || { echo "Install podman first: sudo apt install -y podman"; exit 1; }
echo "== 1/3 Building the Rival OS image (long download) =="
sudo podman build --build-arg BASE=$BASE -t localhost/rival-os:latest .
echo "== 2/3 Creating the installer ISO =="
mkdir -p out
# local build: drop the GitHub update-channel step
sed '/^\[customizations.installer.modules\]/,$!d' disk_config/iso.toml > out/iso.toml
sudo podman run --rm --privileged --security-opt label=type:unconfined_t \
  -v ./out:/output -v ./out/iso.toml:/config.toml:ro -v /var/lib/containers/storage:/var/lib/containers/storage \
  quay.io/centos-bootc/bootc-image-builder:latest --type anaconda-iso --rootfs btrfs localhost/rival-os:latest
echo "== 3/3 Saving =="
sudo mv out/bootiso/install.iso ./RivalOS.iso
sudo chown "$(id -u):$(id -g)" RivalOS.iso
echo "DONE: $(pwd)/RivalOS.iso  -  RivalScriptz"
