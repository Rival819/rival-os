sed -i 's/^NAME=.*/NAME="Rival OS"/; s/^PRETTY_NAME=.*/PRETTY_NAME="Rival OS (by RivalScriptz)"/' /usr/lib/os-release
chmod +x /usr/bin/rival-*
systemctl enable rival-grub.service
sed -i 's/^ID=.*/ID=fedora/' /usr/lib/os-release
