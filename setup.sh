#!/usr/bin/env bash
set -e

# =========================
# Paths & State
# =========================
ROOT_DIR="$(pwd)"
TEMP_DIR="$ROOT_DIR/temp"
STATE_FILE="$TEMP_DIR/UwU.temp"
LOG_FILE="$TEMP_DIR/setup.log"

mkdir -p "$TEMP_DIR"

# =========================
# Run Metadata
# =========================
RUN_ID="$(date '+%Y-%m-%d %H:%M:%S')"
SEPARATOR="============================================================"

# =========================
# Logging Helpers
# =========================
timestamp() {
    date "+%Y-%m-%d %H:%M:%S"
}

log() {
    echo "[$RUN_ID] $*" | tee -a "$LOG_FILE"
}

run() {
    log "RUN: $*"
    "$@" >>"$LOG_FILE" 2>&1
}

# =========================
# State Helpers
# =========================
is_first_setup() {
    [[ ! -f "$STATE_FILE" ]]
}

mark_setup_done() {
    echo "Delete This ReSetup" > "$STATE_FILE"
    log "State file created: $STATE_FILE"
}

# =========================
# Git Repository Updater
# =========================
FAILED_REPOS=()

update_repo() {
    local repo_dir="$1"
    local repo_name
    local branch

    repo_name="$(basename "$repo_dir")"

    log "Checking repository: $repo_name"

    # Check repository
    if [[ ! -d "$repo_dir/.git" ]]; then
        log "SKIP: $repo_name is not a git repository"
        FAILED_REPOS+=("$repo_name (not a git repo)")
        return 0
    fi

    # Check Git configuration
    if ! git -C "$repo_dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        log "SKIP: $repo_name has invalid git configuration"
        FAILED_REPOS+=("$repo_name (invalid config)")
        return 0
    fi

    # Check origin
    if ! git -C "$repo_dir" remote get-url origin >/dev/null 2>&1; then
        log "SKIP: $repo_name has no origin remote"
        FAILED_REPOS+=("$repo_name (no origin)")
        return 0
    fi

    # Check branch
    branch="$(git -C "$repo_dir" branch --show-current)"

    if [[ -z "$branch" ]]; then
        log "SKIP: $repo_name is in detached HEAD state"
        FAILED_REPOS+=("$repo_name (detached HEAD)")
        return 0
    fi

    # Stash local changes
    log "Stashing local changes: $repo_name"

    if ! git -C "$repo_dir" stash push -u \
        -m "Auto stash before update $(date '+%Y-%m-%d %H:%M:%S')" \
        >>"$LOG_FILE" 2>&1; then

        log "SKIP: $repo_name stash failed"
        FAILED_REPOS+=("$repo_name (stash failed)")
        return 0
    fi

    # Pull latest changes
    log "Pulling repository: $repo_name"

    if ! git -C "$repo_dir" pull --ff-only >>"$LOG_FILE" 2>&1; then
        log "SKIP: $repo_name pull failed"
        log "Local changes remain safely stashed: $repo_name"

        FAILED_REPOS+=("$repo_name (pull failed)")
        return 0
    fi

    log "Repository updated: $repo_name"
}

update_all_repos() {
    log "=== REPOSITORY UPDATE START ==="

    local repo_dir

    for repo_dir in "$ROOT_DIR"/external/DirmdsLab/*; do
        [[ -d "$repo_dir" ]] || continue

        update_repo "$repo_dir"
    done

    log "=== REPOSITORY UPDATE END ==="
}

print_failed_repos() {
    echo
    echo "$SEPARATOR"
    echo "Repositories that were not pulled:"
    echo "$SEPARATOR"

    if [[ ${#FAILED_REPOS[@]} -eq 0 ]]; then
        echo "All repositories updated successfully."
    else
        printf '%s\n' "${FAILED_REPOS[@]}"
    fi

    echo "$SEPARATOR"
}

# =========================
# Always Run Tasks
# =========================
always_run() {
    log "=== ALWAYS RUN TASKS START ==="

    # Art-cli
    run rm -rf "$HOME/Documents/art-cli"
    run ln -sf "$ROOT_DIR/external/DirmdsLab/Art" "$HOME/Documents/art-cli"

    # Tmux
    run rm -rf "$HOME/.tmux.conf"
    run ln -sf "$ROOT_DIR/user/.tmux.conf" "$HOME/.tmux.conf"

    # Nano
    run rm -rf "$HOME/.nanorc"
    run ln -sf "$ROOT_DIR/user/.nanorc" "$HOME/.nanorc"

    # btop
    run rm -rf "$HOME/.config/btop"
    run ln -sf "$ROOT_DIR/user/.config/btop" "$HOME/.config/btop"

    # cava
    run rm -rf "$HOME/.config/cava"
    run ln -sf "$ROOT_DIR/user/.config/cava" "$HOME/.config/cava"

    # Fish
    rm -rf "$HOME/.config/fish"
    mkdir -p "$HOME/.config/fish"
    ln -sf "$ROOT_DIR/user/.config/fish/config.fish" "$HOME/.config/fish/config.fish"

    # foot
    run rm -rf "$HOME/.config/foot"
    run ln -sf "$ROOT_DIR/user/.config/foot" "$HOME/.config/foot"

    # hypr
    run rm -rf "$HOME/.config/hypr"
    run ln -sf "$ROOT_DIR/user/.config/hypr" "$HOME/.config/hypr"

    # hyprland app
    run rm -rf "$HOME/File/Software/App/hyprland"
    run ln -sf "$ROOT_DIR/user/File/Software/App/hyprland" "$HOME/File/Software/App/hyprland"

    # Thunar
    run rm -rf "$HOME/.config/Thunar"
    run ln -sf "$ROOT_DIR/user/.config/Thunar" "$HOME/.config/Thunar"

    # Kitty
    run rm -rf "$HOME/.config/kitty"
    run ln -sf "$ROOT_DIR/user/.config/kitty" "$HOME/.config/kitty"

    # kitty app
    run rm -rf "$HOME/File/Software/App/kitty"
    run ln -sf "$ROOT_DIR/user/File/Software/App/kitty" "$HOME/File/Software/App/kitty"

    # kitty-audio
    run rm -rf "$HOME/File/Software/App/cava"
    run ln -sf "$ROOT_DIR/user/File/Software/App/cava" "$HOME/File/Software/App/cava"

    # foot-audio
    run rm -rf "$HOME/File/Software/App/foot"
    run ln -sf "$ROOT_DIR/user/File/Software/App/foot" "$HOME/File/Software/App/foot"

    # mako
    run rm -rf "$HOME/.config/mako"
    run ln -sf "$ROOT_DIR/user/.config/mako" "$HOME/.config/mako"

    # mpv
    run chmod +x "$ROOT_DIR/external/DirmdsLab/mpv-setup/linux_setup.sh"
    run bash -c 'cd "$1" && ./linux_setup.sh' _ "$ROOT_DIR/external/DirmdsLab/mpv-setup"
    run ln -s "$HOME/Playlists" "$HOME/.config/mpv/playlists"

    # MangoHud (Copy)
    run rm -rf "$HOME/.config/MangoHud"
    run cp -r "$ROOT_DIR/user/.config/MangoHud" "$HOME/.config/MangoHud"

    # fastfetch
    run rm -rf "$HOME/.config/fastfetch"
    run ln -sf "$ROOT_DIR/user/.config/fastfetch" "$HOME/.config/fastfetch"

    # quickshell
    run rm -rf "$HOME/.config/quickshell"
    run ln -sf "$ROOT_DIR/external/DirmdsLab/quickshell" "$HOME/.config/quickshell"

    # wofi
    run rm -rf "$HOME/.config/wofi"
    run ln -sf "$ROOT_DIR/user/.config/wofi" "$HOME/.config/wofi"

    # mimeapps.list
    run rm -rf "$HOME/.config/mimeapps.list"
    run ln -sf "$ROOT_DIR/user/.config/mimeapps.list" "$HOME/.config/mimeapps.list"

    # starship.toml
    run rm -rf "$HOME/.config/starship.toml"
    run ln -sf "$ROOT_DIR/user/.config/starship.toml" "$HOME/.config/starship.toml"

    # Script
    run rm -rf "$HOME/File/Script"
    run ln -sf "$ROOT_DIR/external/DirmdsLab/Script/linux" "$HOME/File/Script"

    log "=== ALWAYS RUN TASKS END ==="
}

# =========================
# First Setup Only Tasks
# =========================
first_setup_only() {
    log "=== FIRST SETUP TASKS START ==="
    log "Clone external repositories"

    # DirmdsLab Repo
    run mkdir -p "$ROOT_DIR/external/DirmdsLab"

    clone_if_missing() {
        local repo_url="$1"
        local repo_dir="$2"
        shift 2

        if [[ -d "$repo_dir/.git" ]]; then
            log "skip: $repo_dir already exists"
            return 0
        fi

        if [[ -d "$repo_dir" ]]; then
            log "skip: $repo_dir already exists (not a git repo)"
            return 0
        fi

        run git clone "$@" "$repo_url" "$repo_dir"
    }

    # Art
    clone_if_missing \
        "https://github.com/DirmdsLab/Art.git" \
        "$ROOT_DIR/external/DirmdsLab/Art"

    # Script
    clone_if_missing \
        "https://github.com/DirmdsLab/Script.git" \
        "$ROOT_DIR/external/DirmdsLab/Script"

    # mpv-setup
    clone_if_missing \
        "https://github.com/DirmdsLab/mpv-setup.git" \
        "$ROOT_DIR/external/DirmdsLab/mpv-setup"

    # catppuccin
    clone_if_missing \
        "https://github.com/DirmdsLab/catppuccin-tmux.git" \
        "$ROOT_DIR/external/DirmdsLab/catppuccin-tmux" \
        -b v2.3.0

    # quickshell
    clone_if_missing \
        "https://github.com/DirmdsLab/quickshell.git" \
        "$ROOT_DIR/external/DirmdsLab/quickshell"

    # Home Folder
    run chmod +x "$ROOT_DIR/external/DirmdsLab/Script/linux/setup/storage-tree.sh"
    run "$ROOT_DIR/external/DirmdsLab/Script/linux/setup/storage-tree.sh" internal "$HOME"

    # .local
    run cp -r "$ROOT_DIR/user/.local" "$HOME/"

    # Tmux
    run rm -rf "$HOME/.config/tmux"
    run mkdir -p "$HOME/.config/tmux/plugins/catppuccin/"
    run cp -r "$ROOT_DIR/external/DirmdsLab/catppuccin-tmux" "$HOME/.config/tmux/plugins/catppuccin/tmux"

    # Themes
    run mkdir -p "$HOME/.themes"

    run rm -rf "$ROOT_DIR/external/themes/gtk/Graphite-Dark-nord"
    run mkdir -p "$ROOT_DIR/external/themes/gtk/Graphite-Dark-nord"
    run tar -xf "$ROOT_DIR/external/themes/gtk/Graphite-Dark-nord.tar.xz" -C "$ROOT_DIR/external/themes/gtk/Graphite-Dark-nord"
    run cp -r "$ROOT_DIR/external/themes/gtk/Graphite-Dark-nord/Graphite-Dark-nord" "$HOME/.themes"

    # Cursor
    run mkdir -p "$HOME/.icons"

    run rm -rf "$ROOT_DIR/external/themes/cursor/Bibata-Modern-Ice"
    run mkdir -p "$ROOT_DIR/external/themes/cursor/Bibata-Modern-Ice"
    run tar -xf "$ROOT_DIR/external/themes/cursor/Bibata-Modern-Ice.tar.xz" -C "$ROOT_DIR/external/themes/cursor/Bibata-Modern-Ice"
    run cp -r "$ROOT_DIR/external/themes/cursor/Bibata-Modern-Ice/Bibata-Modern-Ice" "$HOME/.icons"

    # Icon
    run rm -rf "$ROOT_DIR/external/themes/icon/01-Colloid"
    run mkdir -p "$ROOT_DIR/external/themes/icon/01-Colloid"
    run tar -xf "$ROOT_DIR/external/themes/icon/01-Colloid.tar.xz" -C "$ROOT_DIR/external/themes/icon/01-Colloid"
    run cp -r "$ROOT_DIR/external/themes/icon/01-Colloid/"* "$HOME/.icons"

    # Font
    run fc-cache -fv

    # Apply themes
    run echo "Run 'nwg-look' to apply themes"

    log "=== FIRST SETUP TASKS END ==="
}

# =========================
# Main
# =========================
echo -e "\n$SEPARATOR" >>"$LOG_FILE"
log "Setup script started"

if is_first_setup; then
    log "First setup detected"

    first_setup_only

    mark_setup_done
else
    log "First setup already done, updating repositories"

    update_all_repos
fi

always_run

# Final report
if ! is_first_setup; then
    print_failed_repos
fi

log "Setup script finished"
echo "$SEPARATOR" >>"$LOG_FILE"
