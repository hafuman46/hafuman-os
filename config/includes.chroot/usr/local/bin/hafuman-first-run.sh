#!/bin/bash
FLAG="$HOME/.config/.hafuman_v3_initialized"
if [ -f "$FLAG" ]; then
    exit 0
fi

# Apply dark global theme immediately
if command -v lookandfeeltool >/dev/null 2>&1; then
    lookandfeeltool -a org.kde.breezedark.desktop >/dev/null 2>&1 || true
fi

# Wait until plasmashell DBus interface is truly ready
DBUS_CMD=""
for candidate in qdbus-qt5 qdbus qdbus6; do
    if command -v "$candidate" >/dev/null 2>&1; then
        DBUS_CMD="$candidate"
        break
    fi
done

if [ -n "$DBUS_CMD" ]; then
    for i in $(seq 1 30); do
        if $DBUS_CMD org.kde.plasmashell /PlasmaShell >/dev/null 2>&1; then
            break
        fi
        sleep 1
    done

    $DBUS_CMD org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = Array("Wallpaper", "org.kde.image", "General");
    d.writeConfig("Image", "file:///usr/share/wallpapers/hafuman/contents/images/1920x1080.png");
    d.writeConfig("FillMode", 2);
}

// Replace default panel with slim top bar + floating center island dock
var oldPanels = panels();
for (var i = 0; i < oldPanels.length; i++) {
    oldPanels[i].remove();
}

// Top slim bar
var topBar = new Panel("org.kde.panel");
topBar.location = "top";
topBar.height = 30;
topBar.floating = false;

var launcher = topBar.addWidget("org.kde.plasma.kickoff");
launcher.currentConfigGroup = ["General"];
launcher.writeConfig("icon", "hafuman-logo");
launcher.writeConfig("alphaSort", true);

topBar.addWidget("org.kde.plasma.panelspacer");
var clock = topBar.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateFormat", "shortDate");
topBar.addWidget("org.kde.plasma.panelspacer");
topBar.addWidget("org.kde.plasma.systemtray");

// Bottom floating center island dock
var dock = new Panel("org.kde.panel");
dock.location = "bottom";
dock.height = 54;
dock.alignment = "center";
dock.floating = true;
dock.hiding = "autohide";
dock.lengthMode = "fit";

var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "applications:opera.desktop",
    "applications:org.kde.dolphin.desktop",
    "applications:org.kde.konsole.desktop",
    "applications:lm-studio.desktop",
    "applications:systemsettings.desktop"
]);
' || true
fi

# Apply icon & widget style cleanly
if command -v kwriteconfig5 >/dev/null 2>&1; then
    kwriteconfig5 --file kdeglobals --group Icons --key Theme Colloid-dark
    kwriteconfig5 --file kdeglobals --group General --key ColorScheme BreezeDark
    kwriteconfig5 --file kdeglobals --group General --key widgetStyle kvantum-dark
    kwriteconfig5 --file kdeglobals --group General --key BrowserApplication opera.desktop
    kwriteconfig5 --file plasmarc --group Theme --key name breeze-dark
    kwriteconfig5 --file kwinrc --group Plugins --key blurEnabled true
    kwriteconfig5 --file kwinrc --group Plugins --key kwin4_effect_translucencyEnabled true
fi

# Rename Install Debian desktop shortcut if present
for f in "$HOME/Desktop/install-debian.desktop" "$HOME/Masaüstü/install-debian.desktop"; do
    if [ -f "$f" ]; then
        sed -i 's/^Name=.*/Name=HAFUMAN OS Kur/' "$f" || true
        sed -i 's/^Icon=.*/Icon=hafuman-logo/' "$f" || true
    fi
done

touch "$FLAG"
