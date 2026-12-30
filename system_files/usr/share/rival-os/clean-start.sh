#!/bin/bash
# Once per user: nothing opens by itself at login. Run as that user.
[ -e ~/.config/rival-clean.done ] && exit 0
mkdir -p ~/.config/autostart
printf '[Desktop Entry]\nType=Application\nName=Steam\nExec=steam -silent\nHidden=true\n' > ~/.config/autostart/steam.desktop
kwriteconfig6 --file ksmserverrc --group General --key loginMode emptySession   # do not reopen last session
d=~/.var/app/com.discordapp.Discord/config/discord
[ -e "$d/settings.json" ] || { mkdir -p "$d"; echo '{"OPEN_ON_STARTUP": false}' > "$d/settings.json"; }
touch ~/.config/rival-clean.done
