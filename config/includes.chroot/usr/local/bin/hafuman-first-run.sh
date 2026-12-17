#!/bin/bash
FLAG="$HOME/.config/.hafuman_initialized"
if [ -f "$FLAG" ]; then
    exit 0
fi

sleep 2
qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = Array("Wallpaper", "org.kde.image", "General");
    d.writeConfig("Image", "file:///usr/share/wallpapers/hafuman/contents/images/1920x1080.png");
}
var p = panels();
for (var i = 0; i < p.length; i++) {
    p[i].floating = true;
    p[i].height = 46;
}
' || true

touch "$FLAG"
