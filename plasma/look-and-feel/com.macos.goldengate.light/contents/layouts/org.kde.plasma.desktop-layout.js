// macOS 27 Golden Gate v1.1.0 — Plasma 6 Desktop Layout (Top Menu Bar + Global Menu + Magnifying Dock)
var allPanels = panels();
for (var i = 0; i < allPanels.length; i++) {
    allPanels[i].remove();
}

// 1. Top Menu Bar (Edge-to-Edge, 28px, Translucent, macOS 27 Order)
var topBar = new Panel("org.kde.panel");
topBar.location = "top";
topBar.height = 28;
topBar.floating = false;
topBar.hiding = "none";
topBar.opacity = "translucent";

var appleMenu = topBar.addWidget("org.51n7.kMenu");
appleMenu.currentConfigGroup = ["Apperance"];
appleMenu.writeConfig("showIcons", true);
appleMenu.writeConfig("width", 220);

var appTitle = topBar.addWidget("com.github.antroids.application-title-bar");
appTitle.currentConfigGroup = ["Appearance"];
appTitle.writeConfig("widgetButtonsAuroraeTheme", "MacGoldenGate-Light");
appTitle.writeConfig("widgetElements", "windowTitle");
appTitle.writeConfig("windowTitleHideEmpty", false);
appTitle.writeConfig("windowTitleUndefined", "Finder    File    Edit    View    Go    Window    Help");
appTitle.writeConfig("windowTitleFontSize", 10);

// Real interactive Global Menu (Qt & GTK apps)
topBar.addWidget("org.kde.plasma.appmenu");

var spacer = topBar.addWidget("org.kde.plasma.panelspacer");
spacer.currentConfigGroup = ["General"];
spacer.writeConfig("expanding", true);

var tray = topBar.addWidget("org.kde.plasma.systemtray");
tray.currentConfigGroup = ["General"];
tray.writeConfig("shownItems", "org.kde.plasma.networkmanagement,org.kde.plasma.battery");
tray.writeConfig("hiddenItems", "org.kde.plasma.weather,org.kde.plasma.clipboard,org.kde.plasma.brightness,org.kde.plasma.volume,org.kde.plasma.bluetooth,org.kde.plasma.notifications,org.kde.plasma.keyboardlayout,org.kde.plasma.devicenotifier,org.kde.plasma.mediacontroller");
tray.writeConfig("iconSpacing", 4);

var cc = topBar.addWidget("KdeControlStation");
cc.currentConfigGroup = ["Appearance"];
cc.writeConfig("darkGlobalTheme", "com.macos.goldengate.dark");
cc.writeConfig("darkTheme", "MacGoldenGateDark");
cc.writeConfig("lightGlobalTheme", "com.macos.goldengate.light");
cc.writeConfig("lightTheme", "MacGoldenGateLight");
cc.writeConfig("preferChangeGlobalTheme", true);
cc.writeConfig("useCustomButtonImage", false);
cc.writeConfig("transparency", true);
cc.writeConfig("animations", true);

var clock = topBar.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateDisplayFormat", 1);
clock.writeConfig("dateFormat", "custom");
clock.writeConfig("customDateFormat", "ddd MMM d");
clock.writeConfig("fontFamily", "SF Pro Text");
clock.writeConfig("fontWeight", 500);

// 2. Bottom Floating Glass Magnifying Dock (Fit Content, Dodge Windows)
var dock = new Panel("org.kde.panel");
dock.location = "bottom";
dock.height = 88;
dock.floating = true;
dock.lengthMode = "fit";
dock.hiding = "dodgewindows";
dock.opacity = "translucent";

dock.addWidget("tt.launchpadPlasma");
var mDock = dock.addWidget("com.macos.goldengate.dock");
mDock.currentConfigGroup = ["General"];
mDock.writeConfig("showOnlyCurrentDesktop", false);
dock.addWidget("org.kde.plasma.trash");
