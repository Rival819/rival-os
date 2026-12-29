# v0.6 - Rival room picture, big purple terminal banner
# Bazzite's room picture is what the login screen shows: put ours in its place
for f in /usr/share/wallpapers/convergence.jxl "$(readlink -f /usr/share/backgrounds/default.jxl)" "$(readlink -f /usr/share/backgrounds/default-dark.jxl)"; do
  cp -f /usr/share/rival-os/art/room.jxl "$f"
done

# Terminal welcome: coloured RIVAL OS letters printed above the welcome text
sed -i '1a [ -t 1 ] && cat /usr/share/rival-os/banner.ans' /usr/libexec/ublue-motd
grep -q banner.ans /usr/libexec/ublue-motd
