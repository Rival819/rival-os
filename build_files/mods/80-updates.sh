# v0.8 - "Rival OS Updates" and Creator Control
dnf5 install -y python3-pyside6 gh git openssl libnotify
python3 -c 'import PySide6.QtQml, PySide6.QtWidgets'
# web uploads drop the "executable" flag
chmod 755 /usr/libexec/rival-helper /usr/bin/rival-creator /usr/bin/rival-creator-cli /usr/bin/rival-updates /usr/bin/rival-update-notify
# version stamp (GitHub writes its own; this covers any other way of building)
[ -s /usr/share/rival-os/version ] || date -u +%Y%m%d%H%M%S > /usr/share/rival-os/version
# Bazzite's own automatic updates are left exactly as they are.
# the hidden CREATOR folder gets the control app
mkdir -p /etc/skel/.CREATOR
printf '[Desktop Entry]\nType=Application\nName=Creator Control\nExec=rival-creator\nIcon=applications-development\n' > /etc/skel/.CREATOR/creator-control.desktop
chmod 755 /etc/skel/.CREATOR/creator-control.desktop
