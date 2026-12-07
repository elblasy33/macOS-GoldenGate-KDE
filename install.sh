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
  --no-deps       Skip system package installation (kvantum, git, curl, rsync)
  --no-reload     Do not restart plasmashell / reconfigure KWin at the end
  --dry-run       Check environment & show planned steps without changing files
  -h, --help      Show this help message
EOF
}

for arg in "$@"; do
    case "$arg" in
        --dark)      MODE="dark" ;;
        --light)     MODE="light" ;;
        --no-deps)   INSTALL_DEPS=false ;;
        --no-reload) RELOAD_PLASMA=false ;;
        --dry-run)   DRY_RUN=true ;;
        -h|--help)   usage; exit 0 ;;
        *)           err "Unknown option: $arg"; usage; exit 1 ;;
    esac
done

cleanup() {
    if [[ -n "$TMP_CLONE" && -d "$TMP_CLONE" ]]; then
        rm -rf "$TMP_CLONE"
    fi
}
trap cleanup EXIT

# ------------------------------------------------------------------------------
# 1. Verify KDE Plasma 6 environment
# ------------------------------------------------------------------------------
info "Checking KDE Plasma 6 environment..."
if ! command -v kwriteconfig6 >/dev/null 2>&1; then
    err "kwriteconfig6 not found. This theme requires KDE Plasma 6."
    exit 1
fi
PLASMA_VER="$(plasmashell --version 2>/dev/null | head -n1 || echo 'Plasma 6')"
ok "Detected: ${PLASMA_VER} (mode: ${MODE})"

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
    info "[DRY RUN] Would install dependencies (enabled=${INSTALL_DEPS}), back up configs, install all 10 Plasma Appearance categories + KWin + GTK3/4 + Konsole + Flatpak overrides, and apply mode=${MODE}."
    ok "Dry run passed!"
    exit 0
fi

# ------------------------------------------------------------------------------
# 3. Install System Dependencies (Kvantum, git, curl, rsync)
# ------------------------------------------------------------------------------
install_system_deps() {
    local need_kvantum=false
    if ! command -v kvantummanager >/dev/null 2>&1; then
        need_kvantum=true
    fi
    if [[ "$need_kvantum" == false ]] && command -v git >/dev/null 2>&1 && command -v curl >/dev/null 2>&1 && command -v rsync >/dev/null 2>&1; then
        ok "All system dependencies already installed (kvantum, git, curl, rsync)."
        return 0
    fi

    info "Installing required system dependencies (kvantum, git, curl, rsync)..."
    if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update -qq
        sudo apt-get install -y qt6-style-kvantum qt6-style-kvantum-themes git curl rsync || \
        sudo apt-get install -y qt6-style-kvantum git curl rsync || \
        warn "Could not install qt6-style-kvantum via apt; install Kvantum manually if needed."
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -Sy --needed --noconfirm kvantum kvantum-qt5 git curl rsync || \
        sudo pacman -Sy --needed --noconfirm kvantum git curl rsync
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y kvantum git curl rsync
    elif command -v zypper >/dev/null 2>&1; then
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
           plasma-org.kde.plasma.desktop-appletsrc gtk-3.0/settings.ini gtk-4.0/settings.ini \
           Kvantum/kvantum.kvconfig; do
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
cp -a "$SCRIPT_DIR/bin/golden-gate-glass" "$HOME/.local/bin/golden-gate-glass"
chmod +x "$HOME/.local/bin/golden-gate-glass"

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
            [[ "$bn" == "index.theme" || "$bn" == "cursors" || "$bn" == "cursors_scalable" || "$bn" == "icon-theme.cache" ]] && continue
            ln -sfn "../$base_name/$bn" "$dst_dir/$bn"
        done
        sed -e "s/^Name=.*/Name=${disp_name}/" \
            -e "s/^Comment=.*/Comment=${disp_name} icon theme for KDE Plasma 6./" \
            "$base_dir/index.theme" > "$dst_dir/index.theme"
    fi
done
ok "MacGoldenGate-dark & MacGoldenGate-light icon themes ready."

# ------------------------------------------------------------------------------
# 8. Apply Theme, KWin, Fonts, KRunner, Lock Screen, GTK3/4, Konsole & Flatpak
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
plasma-apply-lookandfeel -a "$LNF" 2>/dev/null || true
plasma-apply-colorscheme "$COLOR_SCHEME" 2>/dev/null || true
plasma-apply-cursortheme macOS27-GoldenGate 2>/dev/null || true
plasma-apply-wallpaperimage "$WP_IMG" 2>/dev/null || true

kwriteconfig6 --file kdeglobals --group Icons --key Theme "$ICON_THEME"
kwriteconfig6 --file kdeglobals --group Sounds --key Theme MacGoldenGate
kwriteconfig6 --file ksplashrc --group KSplash --key Engine KSplashQML
kwriteconfig6 --file ksplashrc --group KSplash --key Theme "$LNF"
kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://${WP_IMG}"

# Typography (use SF Pro if installed)
if fc-list : family 2>/dev/null | grep -qi "SF Pro Display"; then
    kwriteconfig6 --file kdeglobals --group WM --key activeFont "SF Pro Display,10,-1,5,600,0,0,0,0,0"
fi
if fc-list : family 2>/dev/null | grep -qi "SF Pro Text"; then
    kwriteconfig6 --file kdeglobals --group General --key font "SF Pro Text,10,-1,5,50,0,0,0,0,0"
    kwriteconfig6 --file kdeglobals --group General --key menuFont "SF Pro Text,10,-1,5,50,0,0,0,0,0"
    kwriteconfig6 --file kdeglobals --group General --key toolBarFont "SF Pro Text,10,-1,5,50,0,0,0,0,0"
    kwriteconfig6 --file kdeglobals --group General --key smallestReadableFont "SF Pro Text,9,-1,5,50,0,0,0,0,0"
else
    warn "SF Pro fonts not detected. Install Apple SF Pro fonts for 100% authentic macOS typography."
fi

# KWin Liquid Glass Blur, Physics Animations & Macsimize
kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key contrastEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key magiclampEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key kwin4_effect_scaleEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key kinetic_scaleEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key kinetic_fadingpopupsEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key kinetic_maximizeEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key macsimize6Enabled true
kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength 11
kwriteconfig6 --file kwinrc --group Effect-blur --key NoiseStrength 1
kwriteconfig6 --file kwinrc --group Effect-diminactive --key DimPanels false
kwriteconfig6 --file kwinrc --group Effect-diminactive --key DimDesktop false

# KRunner Centered Floating Spotlight ("Search or Ask")
kwriteconfig6 --file krunnerrc --group General --key FreeFloating true

# GTK3 & GTK4 Overrides
cp -a "$SCRIPT_DIR/gtk/gtk3-goldengate.css" "$HOME/.config/gtk-3.0/gtk.css"
for gtk_ver in gtk-3.0 gtk-4.0; do
    ini="$HOME/.config/$gtk_ver/settings.ini"
    if [[ -f "$ini" ]]; then
        sed -i "s/^gtk-application-prefer-dark-theme=.*/gtk-application-prefer-dark-theme=${GTK_DARK}/" "$ini"
        sed -i "s/^gtk-cursor-theme-name=.*/gtk-cursor-theme-name=macOS27-GoldenGate/" "$ini"
        sed -i "s/^gtk-icon-theme-name=.*/gtk-icon-theme-name=${ICON_THEME}/" "$ini"
        sed -i "s/^gtk-sound-theme-name=.*/gtk-sound-theme-name=MacGoldenGate/" "$ini"
        sed -i "s/^gtk-menu-images=.*/gtk-menu-images=false/" "$ini"
    fi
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
# 9. Reload KWin & Plasma Shell
# ------------------------------------------------------------------------------
if [[ "$RELOAD_PLASMA" == true ]]; then
    info "Reloading KWin and Plasma Shell..."
    qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || qdbus org.kde.KWin /KWin reconfigure 2>/dev/null || true
    systemctl --user restart plasma-plasmashell.service 2>/dev/null || true
fi

echo ""
ok "macOS 27 Golden Gate (${MODE}) installed successfully!"
echo "  -> Control Liquid Glass transparency anytime with:"
echo "       golden-gate-glass clear | balanced | tinted | opaque"
echo "       golden-gate-glass dark | light"
echo "       golden-gate-glass clean-menus on | off"
echo "  -> Backup of your previous configs: ${BACKUP_DIR}"
