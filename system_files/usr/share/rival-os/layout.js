panels().forEach(p => p.remove());
var p = new Panel; p.location = "bottom"; p.height = 76; p.lengthMode = "fit"; p.floating = true;
p.addWidget("org.kde.plasma.kickoff");
p.addWidget("rival.dock");
p.addWidget("org.kde.plasma.pager");
p.addWidget("org.kde.plasma.systemtray");
p.addWidget("org.kde.plasma.digitalclock");
desktops().forEach(d => {
  d.wallpaperPlugin = "org.kde.image";
  d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
  d.writeConfig("Image", "file:///usr/share/rival-os/art/wallpaper.png");
  d.addWidget("rival.cube", 40, 40, 380, 460);
});
