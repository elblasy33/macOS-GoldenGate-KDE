// macOS 27 Golden Gate — Plasma 6 Desktop Layout (Top Menu Bar + Floating Dock)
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

// Left: Apple Menu
var appleMenu = topBar.addWidget("org.51n7.kMenu");
appleMenu.currentConfigGroup = ["Configuration", "Apperance"];
appleMenu.writeConfig("labelList", "About This Computer,System Preferences...,App Store...,Force Quit...,Sleep,Restart...,Shut Down...,Lock Screen,Log Out");
appleMenu.writeConfig("cmdList", "kinfocenter,systemsettings,plasma-discover,qdbus6 org.kde.kglobalaccel /component/kwin invokeShortcut \"Kill Window\",systemctl suspend,qdbus6 org.kde.LogoutPrompt /LogoutPrompt promptReboot,qdbus6 org.kde.LogoutPrompt /LogoutPrompt promptShutDown,qdbus6 org.freedesktop.ScreenSaver /ScreenSaver Lock,qdbus6 org.kde.LogoutPrompt /LogoutPrompt promptLogout");
appleMenu.writeConfig("iconList", "help-hint,settings-configure,update-none,error,system-suspend,system-reboot,system-shutdown,system-lock-screen,system-log-out");

// Left: Finder / Active App Title Bar
var appTitle = topBar.addWidget("com.github.antroids.application-title-bar");
appTitle.currentConfigGroup = ["Configuration", "Appearance"];
appTitle.writeConfig("widgetButtonsAuroraeTheme", "MacGoldenGate-Light");
appTitle.writeConfig("widgetElements", "windowTitle");
appTitle.writeConfig("windowTitleHideEmpty", false);
appTitle.writeConfig("windowTitleUndefined", "Finder    File    Edit    View    Go    Window    Help");
appTitle.writeConfig("windowTitleFontSize", 10);

// Center: Flexible Expanding Spacer
var spacer = topBar.addWidget("org.kde.plasma.panelspacer");
spacer.currentConfigGroup = ["Configuration", "General"];
spacer.writeConfig("expanding", true);

// Right: Clean macOS 27 System Tray (Wi-Fi & Battery visible; clutter tucked in overflow)
var tray = topBar.addWidget("org.kde.plasma.systemtray");
tray.currentConfigGroup = ["General"];
tray.writeConfig("shownItems", "org.kde.plasma.networkmanagement,org.kde.plasma.battery");
tray.writeConfig("hiddenItems", "org.kde.plasma.weather,org.kde.plasma.clipboard,org.kde.plasma.brightness,org.kde.plasma.volume,org.kde.plasma.bluetooth,org.kde.plasma.notifications,org.kde.plasma.keyboardlayout,org.kde.plasma.devicenotifier,org.kde.plasma.mediacontroller");
tray.writeConfig("iconSpacing", 4);

// Right: macOS Control Center (KdeControlStation)
var cc = topBar.addWidget("KdeControlStation");
cc.currentConfigGroup = ["Configuration", "Appearance"];
cc.writeConfig("darkGlobalTheme", "com.macos.goldengate.dark");
cc.writeConfig("darkTheme", "MacGoldenGateDark");
cc.writeConfig("lightGlobalTheme", "com.macos.goldengate.light");
cc.writeConfig("lightTheme", "MacGoldenGateLight");
cc.writeConfig("preferChangeGlobalTheme", true);
cc.writeConfig("useCustomButtonImage", false);
cc.writeConfig("transparency", true);
cc.writeConfig("animations", true);

// Far Right: macOS Date & Time ("Mon Dec 7  2:53 PM")
var clock = topBar.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Configuration", "Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateDisplayFormat", 1);
clock.writeConfig("dateFormat", "custom");
clock.writeConfig("customDateFormat", "ddd MMM d");
clock.writeConfig("fontFamily", "SF Pro Text");
clock.writeConfig("fontWeight", 500);

// 2. Bottom Floating Glass Dock (Fit Content, Dodge Windows)
var dock = new Panel("org.kde.panel");
dock.location = "bottom";
dock.height = 48;
dock.floating = true;
dock.lengthMode = "fit";
dock.hiding = "dodgewindows";
dock.opacity = "translucent";

dock.addWidget("org.kde.plasma.kickoff");
var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["Configuration", "General"];
tasks.writeConfig("showOnlyCurrentDesktop", false);
tasks.writeConfig("showOnlyCurrentScreen", false);
tasks.writeConfig("showOnlyCurrentActivity", false);
dock.addWidget("org.kde.plasma.trash");
