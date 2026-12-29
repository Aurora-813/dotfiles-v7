#!/usr/bin/env bash
set -Eeuo pipefail
umask 077
REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-v7"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$STATE/backups/$STAMP"
DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

say() { printf '\n==> %s\n' "$*"; }
put() {
    local src="$1" dst="$2"
    [[ -e "$src" ]] || { printf 'SKIP missing: %s\n' "$src"; return 0; }
    if (( DRY_RUN )); then printf 'DRY RUN: %s -> %s\n' "$src" "$dst"; return 0; fi
    mkdir -p "$(dirname "$dst")"
    if [[ -e "$dst" || -L "$dst" ]]; then
        mkdir -p "$BACKUP/$(dirname "$dst")"
        cp -a "$dst" "$BACKUP/$dst"
    fi
    rm -rf "$dst"
    cp -a "$src" "$dst"
    printf 'Installed: %s\n' "$dst"
}
put_contents() {
    local src="$1" dst="$2"
    [[ -d "$src" ]] || { printf 'SKIP missing: %s\n' "$src"; return 0; }
    if (( DRY_RUN )); then printf 'DRY RUN: contents %s -> %s\n' "$src" "$dst"; return 0; fi
    mkdir -p "$dst"
    while IFS= read -r -d '' item; do
        local rel="${item#"$src"/}"
        put "$item" "$dst/$rel"
    done < <(find "$src" -mindepth 1 -maxdepth 1 -print0)
}

say "Checking platform and tools"
[[ -d "$CONFIG" ]] || { (( DRY_RUN )) || mkdir -p "$CONFIG"; }
if ! command -v rsync >/dev/null 2>&1; then
    echo "Note: rsync is not installed; this installer uses cp and does not require it."
fi

say "MangoWM configuration"
put "$REPO/wm/mangowm/config.conf" "$CONFIG/mango/config.conf"
put "$REPO/wm/mangowm/user.conf" "$CONFIG/mango/user.conf"
put_contents "$REPO/wm/mangowm/dms" "$CONFIG/mango/dms"

say "DMS themes and profiles"
put_contents "$REPO/shell/dms/themes" "$CONFIG/dms/themes"
put_contents "$REPO/shell/dms/profiles" "$CONFIG/dms/profiles"

say "GTK appearance"
put_contents "$REPO/appearance/gtk-3.0" "$CONFIG/gtk-3.0"
put_contents "$REPO/appearance/gtk-4.0" "$CONFIG/gtk-4.0"

say "Qt appearance"
for f in qt5ct.conf qt6ct.conf kvantum.kvconfig kdeglobals; do
    [[ -f "$REPO/appearance/qt/$f" ]] || continue
    case "$f" in
      qt5ct.conf) put "$REPO/appearance/qt/$f" "$CONFIG/qt5ct/qt5ct.conf" ;;
      qt6ct.conf) put "$REPO/appearance/qt/$f" "$CONFIG/qt6ct/qt6ct.conf" ;;
      kvantum.kvconfig) put "$REPO/appearance/qt/$f" "$CONFIG/Kvantum/kvantum.kvconfig" ;;
      kdeglobals) put "$REPO/appearance/qt/$f" "$CONFIG/kdeglobals" ;;
    esac
done
put_contents "$REPO/appearance/qt/Kvantum" "$CONFIG/Kvantum"

say "Cava, Ghostty, Vesktop and Matugen"
put "$REPO/applications/cava/config" "$CONFIG/cava/config"
put_contents "$REPO/applications/cava/shaders" "$CONFIG/cava/shaders"
put_contents "$REPO/applications/cava/themes" "$CONFIG/cava/themes"
put "$REPO/applications/ghostty/config" "$CONFIG/ghostty/config"
put_contents "$REPO/applications/ghostty/themes" "$CONFIG/ghostty/themes"
put "$REPO/applications/vesktop/quickCss.css" "$CONFIG/vesktop/settings/quickCss.css"
put "$REPO/applications/vesktop/dank-discord.css" "$CONFIG/vesktop/themes/dank-discord.css"
put "$REPO/palettes/matugen/config.toml" "$CONFIG/matugen/config.toml"
put_contents "$REPO/palettes/matugen/templates" "$CONFIG/matugen/templates"

say "Complete"
echo "Backup location: $BACKUP"
echo "Hardware-specific monitor/output settings were intentionally not installed."
echo "Review DMS profile/theme selection in DMS after logging back in."
echo "Run with --dry-run to preview changes."
