# v0.4 - quieter first boot, more built in, Rival branding
# Bazzite Portal: never start by itself (still in the app menu)
rm -f /etc/skel/.config/autostart/bazzite-portal.desktop /etc/xdg/autostart/bazzite-portal.desktop

# Terminal welcome
cp /usr/share/rival-os/motd.md /usr/share/ublue-os/motd/template.md
rm -f /usr/share/ublue-os/motd/template.sv.md && cp /usr/share/rival-os/motd.md /usr/share/ublue-os/motd/template.sv.md

# OBS built in (no download on first boot)
dnf5 install -y obs-studio || echo "OBS skipped, first boot will fetch it"

# Browser: Brave (built-in ad blocking = less to load). It installs to /opt, so move it into the image.
mkdir -p /var/opt
if curl -fsSL https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo -o /etc/yum.repos.d/brave-browser.repo &&
   rpm --import https://brave-browser-rpm-release.s3.brave.com/brave-core.asc &&
   dnf5 install -y brave-browser; then
  mv /opt/brave.com /usr/lib/brave.com
  printf 'L+ /var/opt/brave.com - - - - /usr/lib/brave.com\n' > /usr/lib/tmpfiles.d/rival-brave.conf
  ln -sf /usr/lib/brave.com/brave/brave-browser /usr/bin/brave-browser-stable
  WEB=brave-browser.desktop
else
  rm -f /etc/yum.repos.d/brave-browser.repo
  dnf5 install -y firefox
  WEB=org.mozilla.firefox.desktop
fi
for t in x-scheme-handler/http x-scheme-handler/https text/html; do
  sed -i "/^\[Default Applications\]/a $t=$WEB" /etc/xdg/mimeapps.list
done
sed -i "s/__BROWSER__/$WEB/" /usr/share/plasma/plasmoids/rival.dock/contents/ui/main.qml

# GE-Proton built in (the biggest first-boot download)
(
  url=$(curl -fsSL https://api.github.com/repos/GloriousEggroll/proton-ge-custom/releases/latest | grep -o 'https://[^"]*GE-Proton[^"]*\.tar\.gz' | grep -v aarch64 | head -1)
  d=/usr/share/steam/compatibilitytools.d/GE-Proton-Rival
  mkdir -p "$d" && curl -fsSL "$url" | tar -xz -C "$d" --strip-components=1 && test -x "$d/proton"
) || { rm -rf /usr/share/steam/compatibilitytools.d/GE-Proton-Rival; echo "GE-Proton skipped, first boot will fetch it"; }

# Logo: replace the Bazzite / Universal Blue / Fedora marks
L=/usr/share/rival-os/art/logo.png
for f in /usr/share/pixmaps/system-logo-white.png /usr/share/pixmaps/fedora*logo*.png \
         /usr/share/plymouth/themes/spinner/watermark.png /usr/share/icons/hicolor/*/apps/bazzite-logo-icon.png \
         /usr/share/icons/hicolor/*/places/bazzite-logo-icon.png; do
  [ -f "$f" ] && cp -f "$L" "$f" || true
done
printf '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="256" height="256"><image width="256" height="256" xlink:href="data:image/png;base64,%s"/></svg>' "$(base64 -w0 $L)" > /tmp/logo.svg
for f in /usr/share/plasma/look-and-feel/*/contents/splash/images/*logo*.svgz; do [ -f "$f" ] && gzip -c /tmp/logo.svg > "$f" || true; done
for f in /usr/share/icons/hicolor/scalable/places/distributor-logo*.svg /usr/share/icons/hicolor/scalable/apps/bazzite*.svg /usr/share/pixmaps/fedora*logo*.svg; do [ -f "$f" ] && cp --remove-destination /tmp/logo.svg "$f" || true; done

# Login screen picture (covers both login managers)
B=/usr/share/rival-os/art/login.png
mkdir -p /etc/plasmalogin.conf.d /etc/sddm.conf.d
printf '[Greeter]\nWallpaperPluginId=org.kde.image\n\n[Greeter][Wallpaper][org.kde.image][General]\nImage=file://%s\n' "$B" > /etc/plasmalogin.conf.d/90-rival.conf
for t in /usr/share/sddm/themes/*/; do [ -d "$t" ] || continue; printf '[General]\ntype=image\nbackground=%s\n' "$B" > "${t}theme.conf.user"; done
