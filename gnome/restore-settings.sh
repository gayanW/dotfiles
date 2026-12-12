#!/bin/bash

# Restore GNOME/dconf settings from dump files exported by export-settings.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DUMP_DIR="$SCRIPT_DIR/settings-dump"

if [ ! -d "$DUMP_DIR" ]; then
    echo "Error: $DUMP_DIR not found. Run export-settings.sh first."
    exit 1
fi

declare -A SETTINGS=(
    ["interface"]="/org/gnome/desktop/interface/"
    ["input-sources"]="/org/gnome/desktop/input-sources/"
    ["wm-keybindings"]="/org/gnome/desktop/wm/keybindings/"
    ["wm-preferences"]="/org/gnome/desktop/wm/preferences/"
    ["peripherals"]="/org/gnome/desktop/peripherals/"
    ["mutter"]="/org/gnome/mutter/"
    ["shell"]="/org/gnome/shell/"
    ["shell-keybindings"]="/org/gnome/shell/keybindings/"
    ["media-keys"]="/org/gnome/settings-daemon/plugins/media-keys/"
    ["power"]="/org/gnome/settings-daemon/plugins/power/"
    ["night-light"]="/org/gnome/settings-daemon/plugins/color/"
    ["notifications"]="/org/gnome/desktop/notifications/"
)

for name in "${!SETTINGS[@]}"; do
    path="${SETTINGS[$name]}"
    file="$DUMP_DIR/$name.dconf"
    if [ ! -f "$file" ]; then
        continue
    fi

    echo ""
    echo "# $name"
    echo "dconf load \"$path\" << 'EOF'"
    cat "$file"
    echo "EOF"
    echo ""
    read -rp "Apply $name? (y/n/q) " confirm
    case "$confirm" in
        y|Y) dconf load "$path" < "$file"; echo "  -> applied." ;;
        q|Q) echo "Quit."; exit 0 ;;
        *)   echo "  -> skipped." ;;
    esac
done

echo ""
echo "Done. You may need to log out and back in for all changes to take effect."
