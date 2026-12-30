# Apps that only exist as Flatpaks go INSIDE the image, so nothing big downloads after installing.
# Skipped on a running PC (a Test), this is for ISO builds only.
[ -e /run/ostree-booted ] && exit 0
chmod 755 /usr/bin/rival-desktop-icons /usr/bin/rival-firstboot /usr/bin/rival-get-apps /usr/libexec/rival-helper /usr/libexec/rival-changes
systemctl enable rival-apps.service rival-apps-update.timer
export FLATPAK_SYSTEM_DIR=/usr/share/rival-os/flatpak
mkdir -p "$FLATPAK_SYSTEM_DIR" /var/tmp /var/roothome
report=/usr/share/rival-os/builtin-apps.log
: > $report
if flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo >>$report 2>&1; then
  # Discord is not listed: its Flatpak runs an unpack step that build servers block.
  apps="net.retrodeck.retrodeck"
  command -v lutris >/dev/null || apps="$apps net.lutris.Lutris"
  command -v obs >/dev/null || apps="$apps com.obsproject.Studio"
  for a in $apps; do
    for try in 1 2 3; do
      flatpak install --system --noninteractive -y flathub "$a" 2>&1 | tee -a $report && break
      sleep 30
    done
    if flatpak info --system "$a" >/dev/null 2>&1; then echo "BUILT IN: $a" | tee -a $report
    else echo "NOT BUILT IN: $a (downloads at first login)" | tee -a $report; fi
  done
  du -sh "$FLATPAK_SYSTEM_DIR" | tee -a $report
else
  echo "NOT BUILT IN: could not reach Flathub" | tee -a $report
  rm -rf /usr/share/rival-os/flatpak     # first login downloads instead
fi
