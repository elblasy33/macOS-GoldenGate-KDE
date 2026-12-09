# macOS 27 Golden Gate for KDE Plasma 6

**English** | [العربية](README.ar.md)

A complete, one-command **macOS 27 Golden Gate** visual & behavioral transformation for **KDE Plasma 6**, covering all 10 Plasma System Settings Appearance categories, **Liquid Glass** refraction & transparency control, **Aqua-Glass traffic lights**, solidified Finder-style sidebars, real **macOS 27 cursors** (with the restored classic glove hands), system sounds, QML splash screens, KWin spring physics, GTK3/GTK4, Konsole, and Flatpak overrides.

<p align="center">
  <img src="screenshots/wallpaper-dark.jpg" width="48%" alt="macOS 27 Golden Gate Dark Wallpaper" />
  <img src="screenshots/wallpaper-light.jpg" width="48%" alt="macOS 27 Golden Gate Light Wallpaper" />
</p>

---

## One-Command Install

Install and apply **macOS 27 Golden Gate Dark** (with automatic backup of your existing configs):

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/elblasy33/macOS-GoldenGate-KDE/main/install.sh)"
```

Or clone and run with options:

```bash
git clone https://github.com/elblasy33/macOS-GoldenGate-KDE.git
cd macOS-GoldenGate-KDE
chmod +x install.sh
./install.sh               # Dark mode + macOS Top Bar & Floating Dock + SDDM (default)
./install.sh --light       # Light mode
./install.sh --keep-layout # Keep your existing panels
./install.sh --no-sddm     # Skip SDDM Login Screen theme
./install.sh --no-deps     # Skip sudo package & SDDM installation
./install.sh --dry-run     # Check environment without modifying anything
```

To revert everything and restore your previous KDE Plasma configuration:

```bash
./uninstall.sh
```

---

## What's Included (All 10 Plasma Appearance Categories)

| Category | Included Theme / Feature |
| :--- | :--- |
| **Global Theme** | `com.macos.goldengate.dark` & `com.macos.goldengate.light` |
| **Colors** | `MacGoldenGateDark` (`#1d1e22` Finder charcoal) & `MacGoldenGateLight` |
| **Application Style** | Kvantum `MacGoldenGateDark` & `MacGoldenGateLight` (solidified sidebars, clean text-driven menus) |
| **Plasma Style** | `MacGoldenGate-Dark` & `MacGoldenGate-Light` (refined Liquid Glass panels & floating dock) |
| **Window Decorations** | Aurorae `MacGoldenGate-Dark` & `MacGoldenGate-Light` (macOS 27 Aqua-Glass traffic lights, uniform corners, seamless `#26282e` titlebar) |
| **Icons** | `MacGoldenGate-dark` & `MacGoldenGate-light` (auto-fetches `MacTahoe-icon-theme` base) |
| **Cursors** | `macOS27-GoldenGate` (auto-installs 43 authentic macOS 27 cursors from `Juwan-Hwang/macOS27-Cursors`, including the restored classic glove hands) |
| **System Sounds** | `MacGoldenGate` (Apple-inspired crystal Glass/Tink/Pop/Basso/Chime `.ogg` sound pack) |
| **Splash Screen** | QML macOS Golden Gate Dark & Light boot screens with smooth glass progress bar |
| **Wallpapers & Lock Screen** | Golden Gate Dark & Light 16:9 abstract wallpapers automatically applied to Desktop & Lock Screen |
| **Extras** | KWin Blur (`11/1`), `kinetic_scale`, `kinetic_fadingpopups`, `kinetic_maximize`, `macsimize6`, `AquaMediumIcons` Alt+Tab, centered Spotlight KRunner, `KdeControlStation` + `kMenu` + `application-title-bar` plasmoids, Konsole Liquid Glass theme, GTK3/GTK4 overrides, and Flatpak theme access |

---

## Built-in Liquid Glass Slider (`golden-gate-glass`)

Just like macOS 27's **System Settings > Appearance > Liquid Glass**, adjust translucency or switch modes anytime from your terminal:

```bash
golden-gate-glass clear           # Ultra-clear Liquid Glass
golden-gate-glass balanced        # macOS 27 Golden Gate default
golden-gate-glass tinted          # Higher contrast for maximum legibility
golden-gate-glass opaque          # Solid surfaces (no window translucency)

golden-gate-glass dark            # Switch to Golden Gate Dark + wallpaper
golden-gate-glass light           # Switch to Golden Gate Light + wallpaper
golden-gate-glass clean-menus on  # macOS 27 clean text-driven menus (on/off)
```

---

## Requirements & Auto-Handled Dependencies

- **KDE Plasma 6** (`plasmashell`, `kwriteconfig6`, `plasma-apply-*`)
- **Kvantum (Qt6)**, `git`, `curl`, `rsync` — automatically installed by `install.sh` on Debian/Ubuntu/KDE Neon (`apt`), Arch/Manjaro/EndeavourOS (`pacman`), Fedora (`dnf`), and openSUSE (`zypper`).
- **Fonts (Optional):** For 100% identical Apple typography, install `SF Pro Text` & `SF Pro Display` in `~/.local/share/fonts/` (automatically detected and configured by `install.sh`).

---

## Credits

- **macOS 27 Cursors:** [Juwan-Hwang/macOS27-Cursors](https://github.com/Juwan-Hwang/macOS27-Cursors)
- **Icon Base:** [vinceliuice/MacTahoe-icon-theme](https://github.com/vinceliuice/MacTahoe-icon-theme)
- **Plasma Glass & Aurorae Base:** `doncsugar` (Sumac Molten Glass) & `vinceliuice` (MacTahoe)
- **Plasmoids:** `KdeControlStation`, `org.51n7.kMenu`, `com.github.antroids.application-title-bar`

Licensed under **GPLv3**.
