# Changelog

## v1.1.0 (2026-12-09)
- **New:** Pure-QML **macOS Golden Gate Magnifying Dock** (`com.macos.goldengate.dock`) with parabolic hover zoom (`1.0x–1.42x`), launch bounce animation, and macOS running indicator dots.
- **New:** Native PyQt6 **macOS Golden Gate Settings** GUI (`golden-gate-settings` + Application Launcher entry) with **English & Arabic (RTL)** support, per-component Liquid Glass sliders (window translucency, menu translucency, panel contrast/saturation, KWin blur & grain), Panel Colorizer live sync, Auto Dark/Light schedule, OLED Care toggle, Firefox Safari Glass toggle, and GitHub **Software Update** checker.
- **New:** **Panel Colorizer** macOS 27 Liquid Glass presets (`GoldenGate-LiquidGlass-Dock` & `GoldenGate-LiquidGlass-TopBar`) with specular 1px glass rims and live slider-linked opacity.
- **New:** Real interactive **Global Menu** (`org.kde.plasma.appmenu` + `appmenu-gtk-module.service`) in the Top Menu Bar.
- **New:** Full-screen **macOS Launchpad** (`tt.launchpadPlasma`) in the Dock + **`Alt+Space` Spotlight** KRunner shortcut.
- **New:** **macOS 27 Animation Suite** (`sheet` drop-down dialogs, `slideback` focus depth, `280ms` Genie `magiclamp`, `kinetic_*` spring physics, `shakecursor`).
- **New:** **Auto Light/Dark** `systemd --user` timer (`golden-gate-auto.timer`) and **OLED Care** pixel-shift timer (`golden-gate-oled.timer`).
- **New:** **Firefox Safari Liquid Glass** `userChrome.css` installer/restorer (`golden-gate-firefox`) with automatic backup.
- **New:** Dynamic macOS Finder-folder Terminal title (`terminal-title.sh`) + Kitty Liquid Glass profile (`kitty-goldengate.conf`).
- **New:** Full Arabic documentation (`README.ar.md`).

## v1.0.0 (2026-12-07)
- Initial release covering all 10 KDE Plasma 6 Appearance categories, Dark & Light Global Themes, Aurorae Aqua-Glass traffic lights, real macOS 27 cursors, Apple-inspired System Sounds, QML Splash Screens, SDDM Qt6 theme, and `golden-gate-glass` CLI.
