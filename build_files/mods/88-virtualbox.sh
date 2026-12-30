# Copy/paste and shared folders when Rival OS is tried inside VirtualBox. Does nothing on a real PC.
dnf5 install -y virtualbox-guest-additions || { echo "WARNING: VirtualBox guest additions not installed"; exit 0; }
chmod 755 /usr/bin/rival-vm-clipboard /usr/libexec/rival-vm-folders
systemctl enable rival-vm-folders.service
systemctl enable vboxservice.service || echo "WARNING: vboxservice not found"
