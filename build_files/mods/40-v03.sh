# hidden CREATOR folder (created here because web uploads skip hidden folders); remove the old Desktop one
rm -rf /etc/skel/Desktop/CREATOR
mkdir -p /etc/skel/.CREATOR
printf '[Desktop Entry]\nType=Application\nName=Unlock CREATOR docs\nExec=konsole --hold -e rival-creator docs\nIcon=object-locked\n' > /etc/skel/.CREATOR/unlock.desktop
chmod +x /etc/skel/.CREATOR/unlock.desktop
# KWin looks in both effect folders
mkdir -p /usr/share/kwin-wayland/effects && cp -a /usr/share/kwin/effects/rivalcube /usr/share/kwin-wayland/effects/
