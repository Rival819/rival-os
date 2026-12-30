# Clean startup and a themed boot menu
rm -f /etc/skel/.config/autostart/steam.desktop /etc/xdg/autostart/steam.desktop
kwriteconfig6 --file /etc/xdg/ksmserverrc --group General --key loginMode emptySession
chmod 755 /usr/bin/rival-grub /usr/bin/rival-firstboot /usr/share/rival-os/clean-start.sh
# Only during a Test on a running PC: apply right away, so one restart shows the result
if [ -f /var/lib/rival-test/new ]; then
  /usr/bin/rival-grub
  for home in /var/home/*; do
    [ -d "$home/.config" ] || continue
    user=$(stat -c %U "$home")
    runuser -u "$user" -- env HOME="$home" bash /usr/share/rival-os/clean-start.sh
    runuser -u "$user" -- env HOME="$home" bash -c 'touch ~/.config/rival-firstboot.done ~/.config/rival-firstboot.seen ~/.config/rival-tutorial.done'
  done
fi
