#!/usr/bin/env bash
# ==============================================================================
# Nocturne Violet — MangoWM Full Installer for EndeavourOS (No Desktop)
# Usage:
#   ./install.sh                  # Full install (packages + AUR + ly + configs)
#   ./install.sh --no-dm          # Skip installing/enabling Ly display manager
#   ./install.sh --skip-packages  # Deploy/update dotfiles & scripts only
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKIP_PACKAGES=0
NO_DM=0

for arg in "$@"; do
  case "$arg" in
    --skip-packages) SKIP_PACKAGES=1 ;;
    --no-dm)         NO_DM=1 ;;
    -h|--help)
      echo "Usage: $0 [--skip-packages] [--no-dm]"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if [ "${EUID:-$(id -u)}" -eq 0 ]; then
  echo "Error: Run ./install.sh as your regular user (NOT with sudo/root)." >&2
  exit 1
fi

log()  { printf '\n\033[1;35m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }

# ------------------------------------------------------------------------------
# 1. Official Arch / EndeavourOS Packages (No Desktop -> Full Wayland Stack)
# ------------------------------------------------------------------------------
if [ "$SKIP_PACKAGES" -eq 0 ]; then
  log "Requesting sudo privileges..."
  sudo -v

  log "Updating system packages..."
  sudo pacman -Syu --noconfirm

  PACMAN_PKGS=(
    # Core & Wayland portals / auth
    git base-devel xdg-user-dirs
    xdg-desktop-portal xdg-desktop-portal-wlr xdg-desktop-portal-gtk
    polkit polkit-gnome
    qt5-wayland qt6-wayland

    # Audio (PipeWire) & media controls
    pipewire pipewire-pulse pipewire-alsa pipewire-jack wireplumber
    pavucontrol playerctl brightnessctl

    # MangoWM companion stack (bar, launcher, terminal, file manager, tools)
    waybar rofi kitty yazi fastfetch
    hyprpaper mako libnotify
    wl-clipboard cliphist
    grim slurp satty wlr-randr

    # Yazi preview & CLI helpers
    ffmpegthumbnailer poppler jq fd ripgrep fzf zoxide imagemagick

    # Fonts & GTK dark theming
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
    adwaita-icon-theme nwg-look
  )

  if [ "$NO_DM" -eq 0 ]; then
    PACMAN_PKGS+=(ly)
  fi

  log "Installing official packages via pacman..."
  sudo pacman -S --needed --noconfirm "${PACMAN_PKGS[@]}"

  # ----------------------------------------------------------------------------
  # 2. Ensure yay is available & install AUR packages
  # ----------------------------------------------------------------------------
  if ! command -v yay >/dev/null 2>&1; then
    log "yay not found — installing yay-bin from AUR..."
    TMP_YAY="$(mktemp -d)"
    git clone https://aur.archlinux.org/yay-bin.git "$TMP_YAY/yay-bin"
    (cd "$TMP_YAY/yay-bin" && makepkg -si --noconfirm)
    rm -rf "$TMP_YAY"
  fi

  AUR_PKGS=(
    mangowm-git
    helium-browser-bin
    ayugram-desktop-bin
  )

  log "Installing AUR packages via yay (${AUR_PKGS[*]})..."
  yay -S --needed --noconfirm "${AUR_PKGS[@]}"

  # ----------------------------------------------------------------------------
  # 3. Wayland Session Entry, Display Manager (Ly) & Audio Services
  # ----------------------------------------------------------------------------
  if [ ! -f /usr/share/wayland-sessions/mango.desktop ]; then
    log "Creating /usr/share/wayland-sessions/mango.desktop..."
    sudo mkdir -p /usr/share/wayland-sessions
    sudo tee /usr/share/wayland-sessions/mango.desktop >/dev/null <<'EOF'
[Desktop Entry]
Name=MangoWM
Comment=Lightweight wlroots + scenefx Wayland compositor
Exec=mango
Type=Application
DesktopNames=wlroots
EOF
  fi

  if [ "$NO_DM" -eq 0 ]; then
    log "Enabling Ly TUI display manager on tty2..."
    if systemctl list-unit-files 'ly@.service' >/dev/null 2>&1 && \
       systemctl list-unit-files 'ly@.service' | grep -q 'ly@\.service'; then
      sudo systemctl disable getty@tty2.service 2>/dev/null || true
      sudo systemctl enable ly@tty2.service
    elif systemctl list-unit-files ly.service | grep -q 'ly\.service'; then
      sudo systemctl enable ly.service
    else
      warn "Could not detect ly systemd unit automatically; enable manually or run 'mango' from TTY."
    fi
  fi

  log "Enabling PipeWire user audio services..."
  systemctl --user enable pipewire.service pipewire-pulse.service wireplumber.service 2>/dev/null || true
fi

# ------------------------------------------------------------------------------
# 4. User Directories & Dotfiles Deployment
# ------------------------------------------------------------------------------
log "Creating standard XDG directories and media folders..."
xdg-user-dirs-update 2>/dev/null || true
mkdir -p \
  "$HOME/Pictures/Screenshots" \
  "$HOME/Pictures/Wallpapers" \
  "$HOME/.config/fastfetch/logos"

BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d_%H%M%S)"
DIRS=(mango waybar rofi kitty yazi mako fastfetch hypr gtk-3.0 gtk-4.0)

for d in "${DIRS[@]}"; do
  if [ -e "$HOME/.config/$d" ]; then
    mkdir -p "$BACKUP_DIR"
    cp -a "$HOME/.config/$d" "$BACKUP_DIR/$d"
  fi
done
[ -d "$BACKUP_DIR" ] && log "Backed up existing configs to $BACKUP_DIR"

log "Installing Nocturne Violet configs into ~/.config/..."
for d in "${DIRS[@]}"; do
  if [ -d "$SCRIPT_DIR/.config/$d" ]; then
    mkdir -p "$HOME/.config/$d"
    cp -a "$SCRIPT_DIR/.config/$d/." "$HOME/.config/$d/"
  fi
done

log "Setting executable permissions on MangoWM scripts..."
chmod +x "$HOME/.config/mango/scripts/"*.sh

# ------------------------------------------------------------------------------
# 5. Validate MangoWM Config Syntax
# ------------------------------------------------------------------------------
if command -v mango >/dev/null 2>&1; then
  log "Validating MangoWM configuration syntax..."
  mango -c "$HOME/.config/mango/config.conf" -p
  echo "OK: MangoWM config syntax passed!"
else
  warn "'mango' binary not found in PATH yet. Run with full install or: yay -S mangowm-git"
fi

cat <<'EOF'

==============================================================================
 Nocturne Violet (MangoWM) installation complete!
==============================================================================
 Next steps:
  1. Put your wallpapers into: ~/Pictures/Wallpapers/
     (press Super + Shift + W inside MangoWM to pick one with preview)
  2. Optional custom Fastfetch logos: ~/.config/fastfetch/logos/
  3. High refresh rate? Run 'wlr-randr' inside MangoWM and uncomment
     monitorrule in ~/.config/mango/config.conf.
  4. Reboot now:  sudo reboot
     (or start immediately from TTY by running:  mango)
==============================================================================
EOF
