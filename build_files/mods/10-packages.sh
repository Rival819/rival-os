# Bazzite already ships Steam, Proton support, umu, codecs and drivers. Only add what Rival OS needs.
dnf5 install -y kdeplasma-addons qt6-qtdeclarative-devel plymouth-plugin-script os-prober openssl
# Video wallpaper (right-click desktop > Configure > Wallpaper type)
dnf5 install -y plasma-smart-video-wallpaper-reborn || {
  git clone --depth 1 https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn /tmp/vw
  d=/usr/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn
  mkdir -p "$d" && cp -a /tmp/vw/package/. "$d"/
}

# Lutris built in (if the package is not available, 90-builtin-apps.sh packs the Flatpak instead)
dnf5 install -y lutris || echo "WARNING: lutris package not installed"
