#!/usr/bin/env bash
set -e

# =========================
# ROOT PROJECT
# =========================
ROOT="$(pwd)"

# =========================
# FISH
# =========================

# Target file
FISH_FILE="$ROOT/user/.config/fish/config.fish"

# Markers
MARKER_START="# Triger-Add"
MARKER_END="# Triger-End"

# Commands to inject
COMMANDS=(
    "    # command 1"
    "    # command 2"
    "    # command 3"
)

# Validate file
if [[ ! -f "$FISH_FILE" ]]; then
    echo "File not found: $FISH_FILE"
    exit 1
fi

# Validate markers
if [[ $(grep -Fc "$MARKER_START" "$FISH_FILE") -ne 1 ]] ||
   [[ $(grep -Fc "$MARKER_END" "$FISH_FILE") -ne 1 ]]; then
    echo "Fish markers not found or duplicated."
    exit 1
fi

# Check marker order
if ! awk -v start="$MARKER_START" -v end="$MARKER_END" '
    index($0, start) {
        found_start = NR
    }
    index($0, end) {
        found_end = NR
    }
    END {
        exit !(found_start && found_end && found_start < found_end)
    }
' "$FISH_FILE"; then
    echo "Invalid Fish marker order."
    exit 1
fi

# Update commands between markers
COMMAND_FILE=$(mktemp)
TEMP_FILE=$(mktemp)

printf "%s\n" "${COMMANDS[@]}" > "$COMMAND_FILE"

awk -v start="$MARKER_START" -v end="$MARKER_END" -v command_file="$COMMAND_FILE" '
BEGIN {
    while ((getline line < command_file) > 0) {
        commands = commands line "\n"
    }
    close(command_file)
}
index($0, start) {
    print
    printf "%s", commands
    inside = 1
    next
}
index($0, end) {
    inside = 0
    print
    next
}
!inside {
    print
}
' "$FISH_FILE" > "$TEMP_FILE" &&
    mv "$TEMP_FILE" "$FISH_FILE"

rm -f "$COMMAND_FILE" "$TEMP_FILE"

echo "Updated config.fish successfully."



# =========================
# HYPRLAND
# =========================

# Target files
HYPR_FILE="$HOME/.config/hypr/hyprland/monitors/monitors.lua"
MPVPAPER_FILE="$HOME/File/Script/mpvpaper/mpvpaper.sh"
MPVPAPER_LOCK_FILE="$HOME/File/Script/hyprland/hyprlock/hyprlock-script.sh"

# Validate files
if [[ ! -f "$HYPR_FILE" ]]; then
    echo "File not found: $HYPR_FILE"
    exit 1
fi

if [[ ! -f "$MPVPAPER_FILE" ]]; then
    echo "File not found: $MPVPAPER_FILE"
    exit 1
fi

if [[ ! -f "$MPVPAPER_LOCK_FILE" ]]; then
    echo "File not found: $MPVPAPER_LOCK_FILE"
    exit 1
fi

# Get monitor name
MONITOR=$(hyprctl monitors | awk '
/^Monitor / {
    print $2
    exit
}')

# Get highest resolution and refresh rate
MODE=$(hyprctl monitors | awk '
/availableModes:/ {
    for (i = 2; i <= NF; i++) {
        split($i, a, "@")

        res = a[1]
        hz = a[2]
        gsub(/Hz/, "", hz)

        split(res, r, "x")
        pixels = r[1] * r[2]

        hz += 0

        if (pixels > best_pixels || (pixels == best_pixels && hz > best_hz)) {
            best_pixels = pixels
            best_hz = hz
            best_res = res
        }
    }
}
END {
    if (best_res != "") {
        printf "%s@%d\n", best_res, best_hz
    }
}')

# Validate monitor information
if [[ -z "$MONITOR" ]]; then
    echo "Monitor not found."
    exit 1
fi

if [[ -z "$MODE" ]]; then
    echo "Monitor mode not found."
    exit 1
fi

# Apply monitor configuration

# Hyprland
TEMP_FILE=$(mktemp)

awk -v monitor="$MONITOR" -v mode="$MODE" '
    /-- Main monitor/ {
        section = 1
    }

    section && index($0, "hl.monitor({") {
        block = 1
    }

    block && /output[[:space:]]*=/ {
        sub(/"[^"]*"/, "\"" monitor "\"")
    }

    block && /mode[[:space:]]*=/ {
        sub(/"[^"]*"/, "\"" mode "\"")
    }

    {
        print
    }

    block && /\}\)/ {
        block = 0
        section = 0
    }
' "$HYPR_FILE" > "$TEMP_FILE"

mv "$TEMP_FILE" "$HYPR_FILE"

# Mpvpaper
sed -i "s|^OUTPUT_NAME=\".*\"|OUTPUT_NAME=\"$MONITOR\"|" "$MPVPAPER_FILE"

# Hyprlock
sed -i "s|^MONITOR=\"[^\"]*\"|MONITOR=\"$MONITOR\"|" "$MPVPAPER_LOCK_FILE"

echo "Hyprland monitor configuration completed."

# =========================
# FINISHED
# =========================
echo "========================================"
echo "Configuration completed successfully."
echo "Monitor : $MONITOR"
echo "Mode    : $MODE"
echo "========================================"
