# v0.7 - Haruna (video) and Elisa (music) built into the image.
# If a package cannot be installed here, first login fetches the same app instead,
# so a repo hiccup never breaks the ISO build.
# Discord and RetroDECK only come as Flatpaks: rival-firstboot installs them.
for p in haruna elisa-player; do
  dnf5 install -y "$p" || echo "WARNING: $p not installed in the image; first login will add it"
done
