#!/bin/bash

# Export important GNOME/dconf settings to individual dump files
# so they can be restored on a new device.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DUMP_DIR="$SCRIPT_DIR/settings-dump"

mkdir -p "$DUMP_DIR"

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

echo "Exporting GNOME settings to $DUMP_DIR ..."

for name in "${!SETTINGS[@]}"; do
    path="${SETTINGS[$name]}"
    output="$DUMP_DIR/$name.dconf"
    dump=$(dconf dump "$path" 2>/dev/null)
    if [ -n "$dump" ]; then
        echo "$dump" > "$output"
        echo "  exported: $name ($path)"
    else
        echo "  skipped:  $name ($path) - empty"
    fi
done

echo ""
echo "Done. Dump files saved in $DUMP_DIR/"
echo "Commit these files and run restore-settings.sh on a new device."
