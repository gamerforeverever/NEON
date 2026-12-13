#!/data/data/com.termux/files/usr/bin/bash
# NEON PRO MAX — Fish Edition
# One-file installer for Termux.
# Usage: bash install.sh

set -Eeuo pipefail

APP_NAME="NEON PRO MAX"
CONFIG_DIR="$HOME/.config/fish"
CONFIG_FILE="$CONFIG_DIR/config.fish"
BACKUP_DIR="$HOME/.neon-pro-max-backups"
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
FISH_BIN="$PREFIX/bin/fish"

GREEN='\033[1;32m'
CYAN='\033[1;36m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
RESET='\033[0m'

info() { printf "${CYAN}[NEON]${RESET} %s\n" "$*"; }
ok()   { printf "${GREEN}[ OK ]${RESET} %s\n" "$*"; }
warn() { printf "${YELLOW}[WARN]${RESET} %s\n" "$*"; }
die()  { printf "${RED}[FAIL]${RESET} %s\n" "$*" >&2; exit 1; }

# This installer must run in Bash, not sh or Fish.
if [[ -z "${BASH_VERSION:-}" ]]; then
    die "Run this installer with Bash: bash install.sh"
fi

if [[ ! -d "$PREFIX" ]]; then
    die "Termux PREFIX was not found. Run this script inside Termux."
fi

printf "${GREEN}\n"
cat <<'LOGO'
  _   _ _____ ___  _   _
 | \ | | ____/ _ \| \ | |
 |  \| |  _|| | | |  \| |
 | |\  | |__| |_| | |\  |
 |_| \_|_____\___/|_| \_|
       PRO MAX
LOGO
printf "${RESET}\n"
info "Installing the Fish Edition for Termux..."

mkdir -p "$BACKUP_DIR" "$CONFIG_DIR" "$HOME/.termux"

# Install required packages. No external scripts or remote code are downloaded.
info "Updating package lists and installing Fish + Git..."
pkg update -y
pkg install -y fish git

[[ -x "$FISH_BIN" ]] || die "Fish installation was not found at $FISH_BIN"

# Back up existing user configuration before replacing it.
STAMP="$(date '+%Y%m%d-%H%M%S')"
if [[ -f "$CONFIG_FILE" ]]; then
    cp -p "$CONFIG_FILE" "$BACKUP_DIR/config.fish.$STAMP"
    ok "Existing Fish config backed up to $BACKUP_DIR"
fi

if [[ -f "$HOME/.termux/colors.properties" ]]; then
    cp -p "$HOME/.termux/colors.properties" "$BACKUP_DIR/colors.properties.$STAMP"
fi

# Fish configuration. Quoted heredoc keeps Bash from expanding Fish variables.
cat > "$CONFIG_FILE" <<'FISH'
# ============================================================
# NEON PRO MAX — Fish Edition
# Termux / Android
# ============================================================

set -g fish_greeting ""

# Fish syntax colors
set -g fish_color_command brgreen
set -g fish_color_param brcyan
set -g fish_color_quote bryellow
set -g fish_color_error brred
set -g fish_color_autosuggestion brblack
set -g fish_color_comment brblack
set -g fish_color_operator brcyan
set -g fish_color_end brgreen

# Handy aliases
alias ll 'ls -lah'
alias cls 'clear'

# System dashboard
function sysinfo
    set -l model (getprop ro.product.model 2>/dev/null)
    set -l android (getprop ro.build.version.release 2>/dev/null)
    set -l chip (getprop ro.soc.model 2>/dev/null)

    if test -z "$chip"
        set chip (getprop ro.hardware 2>/dev/null)
    end

    set -l ram (awk '
        /MemTotal/ { total=$2 }
        /MemAvailable/ { available=$2 }
        END {
            if (total > 0)
                printf "%.0f MB available / %.0f MB total", available/1024, total/1024
            else
                print "Unavailable"
        }
    ' /proc/meminfo 2>/dev/null)

    set -l storage (df -h "$HOME" 2>/dev/null | awk 'NR == 2 {
        printf "%s used / %s total (%s)", $3, $2, $5
    }')

    set_color brgreen
    echo "╭──────────── SYSTEM DASHBOARD ────────────╮"
    set_color brcyan
    printf "│ DEVICE   "
    set_color white
    echo "$model"
    set_color brcyan
    printf "│ ANDROID  "
    set_color white
    echo "$android"
    set_color brcyan
    printf "│ CHIP     "
    set_color white
    echo "$chip"
    set_color brcyan
    printf "│ RAM      "
    set_color white
    echo "$ram"
    set_color brcyan
    printf "│ STORAGE  "
    set_color white
    echo "$storage"
    set_color brgreen
    echo "╰─────────────────────────────────────────╯"
    set_color normal
end

# Package update helper
function update
    pkg update
    and pkg upgrade
end

function clean
    command clear
end

function reload
    source ~/.config/fish/config.fish
end

function ports
    if command -q ss
        command ss -tuln
    else
        echo "The 'ss' command is unavailable. Install iproute2 with: pkg install iproute2"
    end
end

function neonhelp
    set_color brgreen
    echo "NEON PRO MAX — COMMAND CENTER"
    set_color brcyan
    echo "  sysinfo   System dashboard"
    echo "  update    Update Termux packages"
    echo "  clean     Clear the terminal"
    echo "  reload    Reload this Fish config"
    echo "  ll        Detailed file listing"
    echo "  ports     Show listening network ports"
    echo "  neon      Replay the startup animation"
    set_color normal
end

# Two-line prompt with current directory, time and Git branch.
function fish_prompt
    set_color brgreen
    printf '╭─['
    set_color brcyan
    printf '%s@NEON' "$USER"
    set_color brgreen
    printf ']─['
    set_color brcyan
    date '+%H:%M:%S'
    set_color brgreen
    printf ']\n╰─['
    set_color white
    printf '%s' (prompt_pwd)

    set -l branch (command git branch --show-current 2>/dev/null)
    if test -n "$branch"
        set_color brblack
        printf '  %s' "$branch"
    end

    set_color brgreen
    printf '] ➜ '
    set_color normal
end

# Lightweight startup animation (no extra animation packages needed).
function neon
    command clear
    set_color brgreen
    echo "  NEON SYSTEM BOOT"
    echo "  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    set_color brcyan

    for message in \
        "Initializing terminal..." \
        "Loading shell configuration..." \
        "Checking command environment..." \
        "Preparing system dashboard..." \
        "Starting NEON PRO MAX..."
        echo "  [BOOT] $message"
        sleep 0.12
    end

    set_color brgreen
    printf "  ["
    for i in (seq 1 24)
        printf "█"
        sleep 0.025
    end
    echo "] 100%"
    sleep 0.15
    command clear

    set_color brgreen
    echo
    echo "  ███╗   ██╗███████╗ ██████╗ ███╗   ██╗"
    echo "  ████╗  ██║██╔════╝██╔═══██╗████╗  ██║"
    echo "  ██╔██╗ ██║█████╗  ██║   ██║██╔██╗ ██║"
    echo "  ██║╚██╗██║██╔══╝  ██║   ██║██║╚██╗██║"
    echo "  ██║ ╚████║███████╗╚██████╔╝██║ ╚████║"
    echo "  ╚═╝  ╚═══╝╚══════╝ ╚═════╝ ╚═╝  ╚═══╝"
    set_color brcyan
    echo
    echo "       N E O N   P R O   M A X"
    set_color brgreen
    echo "  ● SYSTEM ONLINE"
    set_color brblack
    echo "  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    set_color normal
    echo "  Type neonhelp for commands."
    echo
end

# Run startup only for interactive Fish sessions.
if status is-interactive
    neon
end
FISH

# Validate the generated Fish config before changing the login shell.
info "Checking Fish configuration syntax..."
if ! "$FISH_BIN" -n "$CONFIG_FILE"; then
    die "Fish config has a syntax error. Your previous config backup is preserved."
fi
ok "Fish configuration syntax is valid."

# Termux palette
cat > "$HOME/.termux/colors.properties" <<'COLORS'
background=#050807
foreground=#d8ffe9
cursor=#39ff88
color0=#080d0a
color1=#ff5555
color2=#39ff88
color3=#e5ff70
color4=#42bfff
color5=#bd93f9
color6=#38e8e8
color7=#d8ffe9
color8=#52665b
color9=#ff7777
color10=#65ff9e
color11=#f1ff99
color12=#75d5ff
color13=#d5a5ff
color14=#75ffff
color15=#ffffff
COLORS
ok "Neon terminal color palette installed."

# Set Fish as the default login shell.
# Termux chsh expects the shell name (e.g. fish), not the full PREFIX path.
info "Setting Fish as the default shell..."
if command -v chsh >/dev/null 2>&1; then
    if chsh -s fish; then
        ok "Fish selected as the default shell."
    else
        warn "Could not change the default shell automatically."
        warn "You can still start Fish with: fish"
    fi
else
    warn "chsh is unavailable. You can still start Fish with: fish"
fi

# Reload terminal settings if the Termux API command is available.
if command -v termux-reload-settings >/dev/null 2>&1; then
    termux-reload-settings || true
fi

printf "\n"
ok "$APP_NAME — Fish Edition installed."
printf "\n"
info "Close Termux completely and reopen it to test automatic Fish startup."
info "Useful commands: neonhelp, sysinfo, update, clean, reload, ports"
info "Backup folder: $BACKUP_DIR"
printf "\n"

# Start Fish in this current session too.
exec "$FISH_BIN"
