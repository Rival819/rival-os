panels().forEach(p => p.remove());
var p = new Panel; p.location = "bottom"; p.height = 76; p.lengthMode = "fit"; p.floating = true;
var k = p.addWidget("org.kde.plasma.kickoff");
k.currentConfigGroup = ["General"]; k.writeConfig("icon", "/usr/share/rival-os/art/icon.png");
p.addWidget("rival.dock");
p.addWidget("rival.desks");
p.addWidget("org.kde.plasma.systemtray");
p.addWidget("rival.clock");
p.addWidget("rival.apps");
desktops().forEach(d => {
  d.wallpaperPlugin = "org.kde.image";
  d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
  d.writeConfig("Image", "file:///usr/share/rival-os/art/wallpaper.png");
  // on the right side, so the app icons have the left side of the desktop
  d.addWidget("rival.cube", screenGeometry(Math.max(d.screen, 0)).width - 420, 40, 380, 460);
});
