panels().forEach(p => p.remove());
var p = new Panel; p.location = "bottom"; p.height = 76; p.lengthMode = "fit"; p.floating = true;
var k = p.addWidget("org.kde.plasma.kickoff");
k.currentConfigGroup = ["General"]; k.writeConfig("icon", "/usr/share/rival-os/art/icon.png");
p.addWidget("rival.dock");
p.addWidget("rival.desks");
p.addWidget("org.kde.plasma.systemtray");
var c = p.addWidget("org.kde.plasma.digitalclock");
c.currentConfigGroup = ["Appearance"]; c.writeConfig("autoFontAndSize", false); c.writeConfig("fontSize", 11);
desktops().forEach(d => {
  d.wallpaperPlugin = "org.kde.image";
  d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
  d.writeConfig("Image", "file:///usr/share/rival-os/art/wallpaper.png");
  d.addWidget("rival.cube", 40, 40, 380, 460);
});
