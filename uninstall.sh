#!/usr/bin/env bash
# ==============================================================================
# macOS 27 Golden Gate — Uninstaller & Config Restorer for KDE Plasma 6
# ==============================================================================

set -euo pipefail

BACKUP_DIR="$HOME/.config/goldengate-backup"

echo "[GoldenGate] Removing macOS 27 Golden Gate theme files..."

rm -rf \
    "$HOME/.local/share/color-schemes/MacGoldenGateDark.colors" \
    "$HOME/.local/share/color-schemes/MacGoldenGateLight.colors" \
    "$HOME/.local/share/aurorae/themes/MacGoldenGate-Dark" \
    "$HOME/.local/share/aurorae/themes/MacGoldenGate-Light" \
    "$HOME/.local/share/plasma/desktoptheme/MacGoldenGate-Dark" \
    "$HOME/.local/share/plasma/desktoptheme/MacGoldenGate-Light" \
    "$HOME/.local/share/plasma/look-and-feel/com.macos.goldengate.dark" \
    "$HOME/.local/share/plasma/look-and-feel/com.macos.goldengate.light" \
    "$HOME/.config/Kvantum/MacGoldenGateDark" \
    "$HOME/.config/Kvantum/MacGoldenGateLight" \
    "$HOME/.local/share/wallpapers/MacGoldenGate-Dark" \
    "$HOME/.local/share/wallpapers/MacGoldenGate-Light" \
    "$HOME/.local/share/sounds/MacGoldenGate" \
    "$HOME/.local/share/icons/MacGoldenGate-dark" \
    "$HOME/.local/share/icons/MacGoldenGate-light" \
    "$HOME/.local/share/icons/macOS27-GoldenGate" \
    "$HOME/.icons/macOS27-GoldenGate" \
    "$HOME/.local/share/konsole/MacGoldenGateDark.colorscheme" \
    "$HOME/.local/bin/golden-gate-glass"

if [[ -d "$BACKUP_DIR" ]]; then
    echo "[GoldenGate] Restoring previous configs from $BACKUP_DIR..."
    for f in kwinrc plasmashellrc kdeglobals plasmarc kscreenlockerrc ksplashrc krunnerrc plasma-org.kde.plasma.desktop-appletsrc; do
        [[ -f "$BACKUP_DIR/$f" ]] && cp -a "$BACKUP_DIR/$f" "$HOME/.config/$f"
    done
    [[ -f "$BACKUP_DIR/Kvantum_kvantum.kvconfig" ]] && cp -a "$BACKUP_DIR/Kvantum_kvantum.kvconfig" "$HOME/.config/Kvantum/kvantum.kvconfig"
    [[ -f "$BACKUP_DIR/gtk-3.0_settings.ini" ]] && cp -a "$BACKUP_DIR/gtk-3.0_settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
    [[ -f "$BACKUP_DIR/gtk-4.0_settings.ini" ]] && cp -a "$BACKUP_DIR/gtk-4.0_settings.ini" "$HOME/.config/gtk-4.0/settings.ini"
fi

qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || true
systemctl --user restart plasma-plasmashell.service 2>/dev/null || true
echo "[OK] macOS 27 Golden Gate uninstalled and previous configuration restored."
