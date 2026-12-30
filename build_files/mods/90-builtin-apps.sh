# Apps that only exist as Flatpaks go INSIDE the image, so nothing big downloads after installing.
# Skipped on a running PC (a Test), this is for ISO builds only.
[ -e /run/ostree-booted ] && exit 0
chmod 755 /usr/bin/rival-desktop-icons /usr/bin/rival-firstboot /usr/libexec/rival-helper /usr/libexec/rival-changes
systemctl enable rival-apps.service rival-apps-update.timer
export FLATPAK_SYSTEM_DIR=/usr/share/rival-os/flatpak
mkdir -p "$FLATPAK_SYSTEM_DIR"
if flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo; then
  apps="net.retrodeck.retrodeck com.discordapp.Discord"
  command -v obs >/dev/null || apps="$apps com.obsproject.Studio"
  for a in $apps; do
    # if one cannot be built in, first login downloads it instead
    flatpak install --system --noninteractive -y flathub "$a" || echo "WARNING: $a not built in"
  done
  du -sh "$FLATPAK_SYSTEM_DIR"
  flatpak list --system --app
else
  rm -rf /usr/share/rival-os/flatpak     # no internet to Flathub: first login downloads instead
fi
