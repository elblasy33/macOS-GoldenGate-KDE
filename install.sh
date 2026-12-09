#!/usr/bin/env bash
# ==============================================================================
# macOS 27 Golden Gate — Unified One-Command Installer for KDE Plasma 6
# Repository: https://github.com/elblasy33/macOS-GoldenGate-KDE
# ==============================================================================

set -euo pipefail

REPO_URL="https://github.com/elblasy33/macOS-GoldenGate-KDE.git"
CURSORS_REPO="https://github.com/Juwan-Hwang/macOS27-Cursors.git"
ICONS_REPO="https://github.com/vinceliuice/MacTahoe-icon-theme.git"

MODE="dark"
INSTALL_DEPS=true
INSTALL_SDDM=true
APPLY_LAYOUT=true
RELOAD_PLASMA=true
DRY_RUN=false
TMP_CLONE=""

# Colors
BLUE='\033[1;34m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
NC='\033[0m'

info()  { printf "${BLUE}[GoldenGate]${NC} %s\n" "$*"; }
ok()    { printf "${GREEN}[OK]${NC} %s\n" "$*"; }
warn()  { printf "${YELLOW}[WARN]${NC} %s\n" "$*"; }
err()   { printf "${RED}[ERROR]${NC} %s\n" "$*" >&2; }

usage() {
    cat <<EOF
macOS 27 Golden Gate — KDE Plasma 6 Installer

Usage:
  ./install.sh [OPTIONS]

Options:
  --dark          Install & apply macOS Golden Gate Dark (default)
  --light         Install & apply macOS Golden Gate Light
  --keep-layout   Keep your current Plasma panels (do not apply macOS Top Bar + Dock layout)
  --no-sddm       Skip SDDM Login Screen theme installation
  --no-deps       Skip sudo package installation (also skips SDDM)
  --no-reload     Do not restart plasmashell / reconfigure KWin at the end
  --dry-run       Check environment & show planned steps without changing files
  -h, --help      Show this help message
EOF
}

for arg in "$@"; do
    case "$arg" in
        --dark)        MODE="dark" ;;
        --light)       MODE="light" ;;
        --keep-layout) APPLY_LAYOUT=false ;;
        --no-sddm)     INSTALL_SDDM=false ;;
        --no-deps)     INSTALL_DEPS=false; INSTALL_SDDM=false ;;
        --no-reload)   RELOAD_PLASMA=false ;;
        --dry-run)     DRY_RUN=true ;;
        -h|--help)     usage; exit 0 ;;
        *)             err "Unknown option: $arg"; usage; exit 1 ;;
    esac
done

cleanup() {
    if [[ -n "$TMP_CLONE" && -d "$TMP_CLONE" ]]; then
        rm -rf "$TMP_CLONE"
    fi
}
trap cleanup EXIT

# Helper: create or update key=value inside [Settings] of an INI file
set_ini_key() {
    local file="$1" key="$2" val="$3"
    mkdir -p "$(dirname "$file")"
    if [[ ! -f "$file" ]]; then
        printf "[Settings]\n%s=%s\n" "$key" "$val" > "$file"
        return
    fi
    if ! grep -q '^\[Settings\]' "$file"; then
        printf "\n[Settings]\n" >> "$file"
    fi
    if grep -q "^${key}=" "$file"; then
        sed -i "s|^${key}=.*|${key}=${val}|" "$file"
    else
        printf "%s=%s\n" "$key" "$val" >> "$file"
    fi
}

# ------------------------------------------------------------------------------
# 1. Verify KDE Plasma 6 environment
# ------------------------------------------------------------------------------
info "Checking KDE Plasma 6 environment..."
if ! command -v kwriteconfig6 >/dev/null 2>&1; then
    err "kwriteconfig6 not found. This theme requires KDE Plasma 6."
    exit 1
fi
PLASMA_VER="$(plasmashell --version 2>/dev/null | head -n1 || echo 'Plasma 6')"
ok "Detected: ${PLASMA_VER} (mode: ${MODE}, layout: ${APPLY_LAYOUT}, sddm: ${INSTALL_SDDM})"

# ------------------------------------------------------------------------------
# 2. Locate or clone repository (supports curl | bash one-liner!)
# ------------------------------------------------------------------------------
SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
    CANDIDATE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    if [[ -d "${CANDIDATE}/color-schemes" && -d "${CANDIDATE}/aurorae" ]]; then
        SCRIPT_DIR="$CANDIDATE"
    fi
fi

if [[ -z "$SCRIPT_DIR" ]]; then
    if ! command -v git >/dev/null 2>&1; then
        err "git is required to clone ${REPO_URL}. Please install git first."
        exit 1
    fi
    TMP_CLONE="$(mktemp -d /tmp/macos-goldengate-kde.XXXXXX)"
    info "Cloning macOS-GoldenGate-KDE into ${TMP_CLONE}..."
    if [[ "$DRY_RUN" == false ]]; then
        git clone --depth 1 "$REPO_URL" "$TMP_CLONE"
    fi
    SCRIPT_DIR="$TMP_CLONE"
fi

if [[ "$DRY_RUN" == true ]]; then
    info "[DRY RUN] Would install deps=${INSTALL_DEPS}, sddm=${INSTALL_SDDM}, layout=${APPLY_LAYOUT}, back up configs, install all 10 Plasma Appearance categories + KWin + GTK3/4 + Konsole + Flatpak overrides, and apply mode=${MODE}."
    ok "Dry run passed!"
    exit 0
fi

# ------------------------------------------------------------------------------
# 3. Install System Dependencies (Kvantum, git, curl, rsync, Inter font fallback)
# ------------------------------------------------------------------------------
install_system_deps() {
    local need_kvantum=false need_font=false
    command -v kvantummanager >/dev/null 2>&1 || need_kvantum=true
    fc-list : family 2>/dev/null | grep -qiE "SF Pro|Inter" || need_font=true

    if [[ "$need_kvantum" == false && "$need_font" == false ]] && command -v git >/dev/null 2>&1 && command -v curl >/dev/null 2>&1 && command -v rsync >/dev/null 2>&1; then
        ok "All system dependencies already installed (kvantum, fonts, git, curl, rsync)."
        return 0
    fi

    info "Installing required system dependencies (kvantum, fonts, git, curl, rsync)..."
    if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update -qq
        sudo apt-get install -y qt6-style-kvantum qt6-style-kvantum-themes fonts-inter git curl rsync || \
        sudo apt-get install -y qt6-style-kvantum git curl rsync || \
        warn "Could not install qt6-style-kvantum via apt; install Kvantum manually if needed."
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -Sy --needed --noconfirm kvantum kvantum-qt5 inter-font git curl rsync || \
        sudo pacman -Sy --needed --noconfirm kvantum git curl rsync
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y kvantum rsms-inter-fonts git curl rsync || \
        sudo dnf install -y kvantum git curl rsync
    elif command -v zypper >/dev/null 2>&1; then
        sudo zypper install -y kvantum-manager kvantum-qt6 inter-fonts git curl rsync || \
        sudo zypper install -y kvantum-manager kvantum-qt6 git curl rsync
    else
        warn "Unknown package manager. Please ensure Kvantum (Qt6), git, curl, and rsync are installed."
    fi
}

if [[ "$INSTALL_DEPS" == true ]]; then
    install_system_deps
else
    info "Skipping system dependency installation (--no-deps)."
fi

# ------------------------------------------------------------------------------
# 4. Automatic Backup of Existing User Configs
# ------------------------------------------------------------------------------
BACKUP_DIR="$HOME/.config/goldengate-backup"
mkdir -p "$BACKUP_DIR"
for rel in kwinrc plasmashellrc kdeglobals plasmarc kscreenlockerrc ksplashrc krunnerrc \
           konsolerc plasma-org.kde.plasma.desktop-appletsrc \
           gtk-3.0/settings.ini gtk-4.0/settings.ini Kvantum/kvantum.kvconfig; do
    src="$HOME/.config/$rel"
    dst="$BACKUP_DIR/${rel//\//_}"
    if [[ -f "$src" && ! -f "$dst" ]]; then
        cp -a "$src" "$dst"
    fi
done
ok "Existing configuration backed up to $BACKUP_DIR"

# ------------------------------------------------------------------------------
# 5. Copy Bundled Theme Assets
# ------------------------------------------------------------------------------
info "Installing Color Schemes, Aurorae, Plasma Styles, Global Themes, Splash, Wallpapers, Sounds, Kvantum, KWin, Plasmoids..."

mkdir -p \
    "$HOME/.local/share/color-schemes" \
    "$HOME/.local/share/aurorae/themes" \
    "$HOME/.local/share/plasma/desktoptheme" \
    "$HOME/.local/share/plasma/look-and-feel" \
    "$HOME/.local/share/plasma/plasmoids" \
    "$HOME/.local/share/wallpapers" \
    "$HOME/.local/share/sounds" \
    "$HOME/.local/share/konsole" \
    "$HOME/.local/share/icons" \
    "$HOME/.icons" \
    "$HOME/.local/share/kwin/effects" \
    "$HOME/.local/share/kwin/scripts" \
    "$HOME/.local/share/kwin/tabbox" \
    "$HOME/.config/Kvantum" \
    "$HOME/.config/gtk-3.0" \
    "$HOME/.config/gtk-4.0" \
    "$HOME/.config/systemd/user" \
    "$HOME/.config/panel-colorizer/presets" \
    "$HOME/.config/kitty" \
    "$HOME/.local/share/goldengate" \
    "$HOME/.local/share/applications" \
    "$HOME/.local/bin"

cp -a "$SCRIPT_DIR/color-schemes/"*.colors "$HOME/.local/share/color-schemes/"
cp -a "$SCRIPT_DIR/aurorae/"* "$HOME/.local/share/aurorae/themes/"
cp -a "$SCRIPT_DIR/plasma/desktoptheme/"* "$HOME/.local/share/plasma/desktoptheme/"
cp -a "$SCRIPT_DIR/plasma/look-and-feel/"* "$HOME/.local/share/plasma/look-and-feel/"
cp -a "$SCRIPT_DIR/plasma/plasmoids/"* "$HOME/.local/share/plasma/plasmoids/"
cp -a "$SCRIPT_DIR/kvantum/"* "$HOME/.config/Kvantum/"
cp -a "$SCRIPT_DIR/wallpapers/"* "$HOME/.local/share/wallpapers/"
cp -a "$SCRIPT_DIR/sounds/"* "$HOME/.local/share/sounds/"
cp -a "$SCRIPT_DIR/konsole/"*.colorscheme "$HOME/.local/share/konsole/"
cp -a "$SCRIPT_DIR/kwin/effects/"* "$HOME/.local/share/kwin/effects/"
cp -a "$SCRIPT_DIR/kwin/scripts/"* "$HOME/.local/share/kwin/scripts/"
cp -a "$SCRIPT_DIR/kwin/tabbox/"* "$HOME/.local/share/kwin/tabbox/"
cp -a "$SCRIPT_DIR/bin/"* "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin/golden-gate-"*
cp -a "$SCRIPT_DIR/systemd/"* "$HOME/.config/systemd/user/"
cp -a "$SCRIPT_DIR/panel-colorizer/presets/"* "$HOME/.config/panel-colorizer/presets/"
cp -a "$SCRIPT_DIR/terminal/terminal-title.sh" "$HOME/.local/share/goldengate/terminal-title.sh"
cp -a "$SCRIPT_DIR/terminal/kitty-goldengate.conf" "$HOME/.config/kitty/goldengate.conf"
cp -a "$SCRIPT_DIR/desktop/golden-gate-settings.desktop" "$HOME/.local/share/applications/golden-gate-settings.desktop"
if [[ -f "$HOME/.bashrc" ]] && ! grep -q "goldengate/terminal-title.sh" "$HOME/.bashrc"; then
    printf '\n# macOS 27 Golden Gate dynamic terminal title\n[ -f "$HOME/.local/share/goldengate/terminal-title.sh" ] && source "$HOME/.local/share/goldengate/terminal-title.sh"\n' >> "$HOME/.bashrc"
fi
systemctl --user daemon-reload 2>/dev/null || true
systemctl --user enable --now appmenu-gtk-module.service 2>/dev/null || true

# Ensure ~/.local/bin is in PATH for golden-gate-glass CLI
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    for rcfile in "$HOME/.bashrc" "$HOME/.zshrc"; do
        if [[ -f "$rcfile" ]] && ! grep -q '\.local/bin' "$rcfile"; then
            printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$rcfile"
        fi
    done
fi

ok "Core macOS 27 Golden Gate assets installed."

# ------------------------------------------------------------------------------
# 6. Install Real macOS 27 Golden Gate Cursors (43 cursors + classic glove hands)
# ------------------------------------------------------------------------------
if [[ ! -d "$HOME/.local/share/icons/macOS27-GoldenGate/cursors" ]]; then
    info "Downloading macOS 27 Golden Gate Cursors (Juwan-Hwang/macOS27-Cursors)..."
    CUR_TMP="$(mktemp -d /tmp/macos27-cursors.XXXXXX)"
    if git clone --depth 1 "$CURSORS_REPO" "$CUR_TMP"; then
        rm -rf "$HOME/.local/share/icons/macOS27-GoldenGate"
        cp -a "$CUR_TMP/themes/linux/macOS27-GoldenGate" "$HOME/.local/share/icons/macOS27-GoldenGate"
        rm -f "$HOME/.local/share/icons/macOS27-GoldenGate/install.sh"
        ok "Installed macOS27-GoldenGate cursor theme."
    else
        warn "Could not download macOS27-Cursors (check network). Continuing..."
    fi
    rm -rf "$CUR_TMP"
else
    ok "macOS27-GoldenGate cursor theme already installed."
fi
ln -sfn "$HOME/.local/share/icons/macOS27-GoldenGate" "$HOME/.icons/macOS27-GoldenGate"

# ------------------------------------------------------------------------------
# 7. Install MacTahoe Icon Base & Generate MacGoldenGate Icon Themes
# ------------------------------------------------------------------------------
if [[ ! -d "$HOME/.local/share/icons/MacTahoe-dark" ]]; then
    info "Downloading MacTahoe icon base (vinceliuice/MacTahoe-icon-theme)..."
    ICON_TMP="$(mktemp -d /tmp/mactahoe-icons.XXXXXX)"
    if git clone --depth 1 "$ICONS_REPO" "$ICON_TMP"; then
        (cd "$ICON_TMP" && bash ./install.sh -d "$HOME/.local/share/icons" -t default >/dev/null 2>&1 || true)
        ok "Installed MacTahoe icon base."
    else
        warn "Could not download MacTahoe-icon-theme. Falling back to system icons."
    fi
    rm -rf "$ICON_TMP"
fi

for pair in "MacGoldenGate-dark:MacTahoe-dark:macOS Golden Gate Dark" "MacGoldenGate-light:MacTahoe-light:macOS Golden Gate Light"; do
    IFS=':' read -r dst_name base_name disp_name <<< "$pair"
    base_dir="$HOME/.local/share/icons/$base_name"
    dst_dir="$HOME/.local/share/icons/$dst_name"
    if [[ -d "$base_dir" ]]; then
        mkdir -p "$dst_dir"
        for entry in "$base_dir"/*; do
            bn="$(basename "$entry")"
            [[ "$bn" == "index.theme" || "$bn" == "cursors" || "$bn" == "cursors_scalable" || "$bn" == "icon-theme.cache" || "$bn" == "places" || "$bn" == "places@2x" ]] && continue
            ln -sfn "../$base_name/$bn" "$dst_dir/$bn"
        done
        # Map 16/22/24px & symbolic user-trash icons (+ @2x) to scalable 3D macOS wire-mesh Trash Can
        if [[ -d "$base_dir/places" ]]; then
            rm -rf "$dst_dir/places" "$dst_dir/places@2x"
            mkdir -p "$dst_dir/places"
            for sub in "$base_dir/places"/*; do
                sbn="$(basename "$sub")"
                if [[ "$sbn" == "16" || "$sbn" == "22" || "$sbn" == "24" || "$sbn" == "symbolic" ]]; then
                    mkdir -p "$dst_dir/places/$sbn"
                    for fn in "$sub"/*; do
                        fbn="$(basename "$fn")"
                        case "$fbn" in
                            user-trash.svg|user-trash-symbolic.svg|trash-empty.svg|trashcan_empty.svg|emptytrash.svg)
                                ln -sfn "../scalable/user-trash.svg" "$dst_dir/places/$sbn/$fbn" ;;
                            user-trash-full.svg|user-trash-full-symbolic.svg|trash-full.svg|trashcan_full.svg)
                                ln -sfn "../scalable/user-trash-full.svg" "$dst_dir/places/$sbn/$fbn" ;;
                            *)
                                ln -sfn "../../../$base_name/places/$sbn/$fbn" "$dst_dir/places/$sbn/$fbn" ;;
                        esac
                    done
                else
                    ln -sfn "../../$base_name/places/$sbn" "$dst_dir/places/$sbn"
                fi
            done
            ln -sfn "places" "$dst_dir/places@2x"
        fi
        sed -e "s/^Name=.*/Name=${disp_name}/" \
            -e "s/^Comment=.*/Comment=${disp_name} icon theme for KDE Plasma 6./" \
            "$base_dir/index.theme" > "$dst_dir/index.theme"
    fi
done
ok "MacGoldenGate-dark & MacGoldenGate-light icon themes ready."

# ------------------------------------------------------------------------------
# 8. Install SDDM Login Screen Theme (Category #10)
# ------------------------------------------------------------------------------
if [[ "$INSTALL_SDDM" == true && -d "$SCRIPT_DIR/sddm/MacGoldenGate-Dark" && -d "/usr/share/sddm/themes" ]]; then
    info "Installing SDDM Login Screen theme (MacGoldenGate-Dark)..."
    if sudo mkdir -p /usr/share/sddm/themes/MacGoldenGate-Dark /etc/sddm.conf.d && \
       sudo cp -a "$SCRIPT_DIR/sddm/MacGoldenGate-Dark/." /usr/share/sddm/themes/MacGoldenGate-Dark/ && \
       printf "[Theme]\nCurrent=MacGoldenGate-Dark\n" | sudo tee /etc/sddm.conf.d/goldengate.conf >/dev/null; then
        ok "SDDM Login Screen set to MacGoldenGate-Dark."
    else
        warn "Could not configure SDDM (sudo required). Skipping SDDM."
    fi
fi

# Refresh Plasma plugin/theme cache before applying
if command -v kbuildsycoca6 >/dev/null 2>&1; then
    kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
fi

# ------------------------------------------------------------------------------
# 9. Apply All 10 Plasma Appearance Categories + Layout, KWin, Fonts, GTK, Konsole
# ------------------------------------------------------------------------------
if [[ "$MODE" == "light" ]]; then
    LNF="com.macos.goldengate.light"
    KV_THEME="MacGoldenGateLight"
    COLOR_SCHEME="MacGoldenGateLight"
    ICON_THEME="MacGoldenGate-light"
    WP_IMG="$HOME/.local/share/wallpapers/MacGoldenGate-Light/contents/images/3840x2160.jpg"
    GTK_DARK="false"
else
    LNF="com.macos.goldengate.dark"
    KV_THEME="MacGoldenGateDark"
    COLOR_SCHEME="MacGoldenGateDark"
    ICON_THEME="MacGoldenGate-dark"
    WP_IMG="$HOME/.local/share/wallpapers/MacGoldenGate-Dark/contents/images/3840x2160.jpg"
    GTK_DARK="true"
fi

info "Applying Global Theme (${LNF}) and all 10 Appearance categories..."
kwriteconfig6 --file "$HOME/.config/Kvantum/kvantum.kvconfig" --group General --key theme "$KV_THEME"

if [[ "$APPLY_LAYOUT" == true ]]; then
    plasma-apply-lookandfeel -a "$LNF" --resetLayout 2>/dev/null || plasma-apply-lookandfeel -a "$LNF" 2>/dev/null || true
else
    plasma-apply-lookandfeel -a "$LNF" 2>/dev/null || true
fi

plasma-apply-colorscheme "$COLOR_SCHEME" 2>/dev/null || true
plasma-apply-cursortheme macOS27-GoldenGate 2>/dev/null || true
plasma-apply-wallpaperimage "$WP_IMG" 2>/dev/null || true

kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle "$([[ "$MODE" == "light" ]] && echo kvantum || echo kvantum-dark)"
kwriteconfig6 --file plasmarc --group Theme --key name "$([[ "$MODE" == "light" ]] && echo MacGoldenGate-Light || echo MacGoldenGate-Dark)"
kwriteconfig6 --file kdeglobals --group Icons --key Theme "$ICON_THEME"
kwriteconfig6 --file kdeglobals --group Sounds --key Theme MacGoldenGate
kwriteconfig6 --file ksplashrc --group KSplash --key Engine KSplashQML
kwriteconfig6 --file ksplashrc --group KSplash --key Theme "$LNF"
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://${WP_IMG}"
kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop --key "_launch" "Alt+Space\tAlt+F2\tSearch,Alt+Space\tAlt+F2\tSearch,KRunner"

# Typography (SF Pro if installed, otherwise Inter fallback)
UI_FONT="Inter"
TITLE_FONT="Inter"
if fc-list : family 2>/dev/null | grep -qi "SF Pro Text"; then
    UI_FONT="SF Pro Text"
fi
if fc-list : family 2>/dev/null | grep -qi "SF Pro Display"; then
    TITLE_FONT="SF Pro Display"
fi
if fc-list : family 2>/dev/null | grep -qiE "SF Pro|Inter"; then
    kwriteconfig6 --file kdeglobals --group General --key font "${UI_FONT},10,-1,5,50,0,0,0,0,0"
    kwriteconfig6 --file kdeglobals --group General --key menuFont "${UI_FONT},10,-1,5,50,0,0,0,0,0"
    kwriteconfig6 --file kdeglobals --group General --key toolBarFont "${UI_FONT},10,-1,5,50,0,0,0,0,0"
    kwriteconfig6 --file kdeglobals --group General --key smallestReadableFont "${UI_FONT},9,-1,5,50,0,0,0,0,0"
    kwriteconfig6 --file kdeglobals --group WM --key activeFont "${TITLE_FONT},10,-1,5,600,0,0,0,0,0"
fi

# Konsole Default Liquid Glass Profile
cat > "$HOME/.local/share/konsole/MacGoldenGate.profile" <<EOF
[Appearance]
ColorScheme=MacGoldenGateDark

[General]
Name=macOS Golden Gate
Parent=FALLBACK/
EOF
kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile "MacGoldenGate.profile"

# KWin Liquid Glass Blur, Physics Animations & Macsimize
kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key contrastEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key magiclampEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key kwin4_effect_scaleEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key kinetic_scaleEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key kinetic_fadingpopupsEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key kinetic_maximizeEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key sheetEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key slidebackEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key shakecursorEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key macsimize6Enabled true
kwriteconfig6 --file kwinrc --group Effect-magiclamp --key AnimationDuration 280
kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength 12
kwriteconfig6 --file kwinrc --group Effect-blur --key NoiseStrength 1
kwriteconfig6 --file kwinrc --group Effect-diminactive --key DimPanels false
kwriteconfig6 --file kwinrc --group Effect-diminactive --key DimDesktop false

# KRunner Centered Floating Spotlight ("Search or Ask")
kwriteconfig6 --file krunnerrc --group General --key FreeFloating true

# GTK3 & GTK4 Settings & CSS Overrides (works even on brand-new machines!)
cp -a "$SCRIPT_DIR/gtk/gtk3-goldengate.css" "$HOME/.config/gtk-3.0/gtk.css"
for gtk_ver in gtk-3.0 gtk-4.0; do
    ini="$HOME/.config/$gtk_ver/settings.ini"
    set_ini_key "$ini" "gtk-application-prefer-dark-theme" "$GTK_DARK"
    set_ini_key "$ini" "gtk-cursor-theme-name" "macOS27-GoldenGate"
    set_ini_key "$ini" "gtk-icon-theme-name" "$ICON_THEME"
    set_ini_key "$ini" "gtk-sound-theme-name" "MacGoldenGate"
    set_ini_key "$ini" "gtk-decoration-layout" "close,minimize,maximize:"
    set_ini_key "$ini" "gtk-font-name" "${UI_FONT}, 10"
    [[ "$gtk_ver" == "gtk-3.0" ]] && set_ini_key "$ini" "gtk-menu-images" "false"
done

gtk4_css="$HOME/.config/gtk-4.0/gtk.css"
touch "$gtk4_css"
if ! grep -q "macOS 27 Golden Gate GTK4 Overrides" "$gtk4_css"; then
    cat "$SCRIPT_DIR/gtk/gtk4-goldengate-override.css" >> "$gtk4_css"
fi

# Flatpak Theme Overrides
if command -v flatpak >/dev/null 2>&1; then
    flatpak override --user \
        --filesystem=xdg-config/gtk-3.0:ro \
        --filesystem=xdg-config/gtk-4.0:ro \
        --filesystem=xdg-config/Kvantum:ro \
        --filesystem=~/.local/share/icons:ro \
        --filesystem=~/.themes:ro 2>/dev/null || true
fi

# ------------------------------------------------------------------------------
# 10. Reload KWin & Plasma Shell
# ------------------------------------------------------------------------------
if [[ "$RELOAD_PLASMA" == true ]]; then
    info "Reloading KWin blur, effects, and Plasma Shell..."
    qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.reconfigureEffect blur 2>/dev/null || true
    qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || qdbus org.kde.KWin /KWin reconfigure 2>/dev/null || true
    qdbus6 org.kde.kglobalaccel /kglobalaccel reloadConfig 2>/dev/null || true
    systemctl --user restart plasma-plasmashell.service 2>/dev/null || true
fi

echo ""
ok "macOS 27 Golden Gate (${MODE}) installed successfully — ALL 10 Appearance categories configured!"
echo "  -> Control Liquid Glass transparency anytime with:"
echo "       golden-gate-glass clear | balanced | tinted | opaque"
echo "       golden-gate-glass dark | light"
echo "       golden-gate-glass clean-menus on | off"
echo "  -> Backup of your previous configs: ${BACKUP_DIR}"
