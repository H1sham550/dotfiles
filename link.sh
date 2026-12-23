#!/usr/bin/env bash
# link.sh — Symlink dotfiles from this repository into $HOME / ~/.config
#
# Usage:
#   ./link.sh --dry-run   Preview every action without changing anything
#   ./link.sh             Create backups (if needed) and symlink entries
#
# Only entries listed in the LINKS array below are managed.
# Add each component here only after we've built and reviewed it.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backups/$(date +%Y%m%d-%H%M%S)"
DRY_RUN=false

if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
  echo "[DRY RUN] No files will be modified."
fi

# Format: "repo_relative_path:absolute_target_path"
LINKS=(
  "hypr:$HOME/.config/hypr"
  "waybar:$HOME/.config/waybar"
  "rofi:$HOME/.config/rofi"
  "swaync:$HOME/.config/swaync"
  "kitty:$HOME/.config/kitty"
  "wallust:$HOME/.config/wallust"
  "wlogout:$HOME/.config/wlogout"
  "quickshell:$HOME/.config/quickshell"
  "nwg-dock-hyprland:$HOME/.config/nwg-dock-hyprland"
  "yazi:$HOME/.config/yazi"
  "Thunar/uca.xml:$HOME/.config/Thunar/uca.xml"
)

if [[ "${#LINKS[@]}" -eq 0 ]]; then
  echo "No links configured yet. Add entries to LINKS in link.sh as we migrate each component."
  exit 0
fi

backed_up=false

for entry in "${LINKS[@]}"; do
  src="$DOTFILES_DIR/${entry%%:*}"
  dest="${entry#*:}"

  if [[ ! -e "$src" ]]; then
    echo "[SKIP] Source missing in repo: $src"
    continue
  fi

  # Already linked to the exact right place
  if [[ -L "$dest" && "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]]; then
    echo "[OK]   Already linked: $dest -> $src"
    continue
  fi

  if $DRY_RUN; then
    if [[ -e "$dest" || -L "$dest" ]]; then
      echo "[PLAN] Backup $dest -> $BACKUP_DIR/"
    fi
    echo "[PLAN] Link   $dest -> $src"
    continue
  fi

  # Backup existing file, directory, or different symlink
  if [[ -e "$dest" || -L "$dest" ]]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dest" "$BACKUP_DIR/"
    backed_up=true
    echo "[BACK] Moved existing $dest -> $BACKUP_DIR/"
  fi

  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  echo "[LINK] $dest -> $src"
done

if $backed_up; then
  echo "Backups saved to: $BACKUP_DIR"
fi
