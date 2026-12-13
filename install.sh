#!/usr/bin/env bash

set -Eeuo pipefail

# Portable installer for Weyne's Neovim configuration.
# Override these when installing on a server:
#   NVIM_CONFIG_REPO=https://github.com/weynechen/nvim.git
#   NVIM_CONFIG_DIR=~/.config/nvim
NVIM_CONFIG_REPO="${NVIM_CONFIG_REPO:-https://github.com/weynechen/nvim.git}"
NVIM_CONFIG_DIR="${NVIM_CONFIG_DIR:-$HOME/.config/nvim}"
MIN_NVIM_MINOR=12

red='\033[0;31m'
green='\033[0;32m'
yellow='\033[0;33m'
nc='\033[0m'

info() { printf '%b[*]%b %s\n' "$green" "$nc" "$*"; }
warn() { printf '%b[!]%b %s\n' "$yellow" "$nc" "$*"; }
error() { printf '%b[x]%b %s\n' "$red" "$nc" "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Usage: ./install.sh [--with-deps]

Installs this configuration into ~/.config/nvim (or NVIM_CONFIG_DIR).
Existing non-git configurations are moved to a timestamped backup.
Set NVIM_CONFIG_REPO to use a mirror or fork.
EOF
}

check_nvim() {
  command -v nvim >/dev/null 2>&1 || error "Neovim not found. Install Neovim 0.12+ first."
  local version minor
  version="$(nvim --version | sed -n '1s/^NVIM v//p')"
  minor="$(printf '%s' "$version" | cut -d. -f2)"
  [[ "$minor" =~ ^[0-9]+$ ]] || error "Cannot determine Neovim version: $version"
  (( minor >= MIN_NVIM_MINOR )) || error "Neovim 0.12+ required, found $version"
  info "Neovim $version found"
}

backup_config() {
  [[ -e "$NVIM_CONFIG_DIR" ]] || return 0
  if [[ -d "$NVIM_CONFIG_DIR/.git" ]]; then
    warn "existing Neovim config is a git repository; leaving it untouched"
    return 1
  fi
  local backup_dir="${NVIM_CONFIG_DIR}.backup.$(date +%Y%m%d-%H%M%S)"
  warn "backing up existing config to $backup_dir"
  mv -- "$NVIM_CONFIG_DIR" "$backup_dir"
}

clone_config() {
  mkdir -p "$(dirname "$NVIM_CONFIG_DIR")"
  info "cloning $NVIM_CONFIG_REPO -> $NVIM_CONFIG_DIR"
  git clone --filter=blob:none "$NVIM_CONFIG_REPO" "$NVIM_CONFIG_DIR"
}

install_deps_arch() {
  sudo pacman -S --needed --noconfirm ripgrep fd lazygit
}

install_deps_debian() {
  sudo apt update
  sudo apt install -y ripgrep fd-find
  command -v lazygit >/dev/null 2>&1 ||
    warn "lazygit is not in apt; install it separately if needed"
}

install_deps_macos() {
  brew install ripgrep fd lazygit
}

install_deps() {
  if [[ -f /etc/arch-release ]]; then
    install_deps_arch
  elif [[ -f /etc/debian_version ]]; then
    install_deps_debian
  elif [[ "${OSTYPE:-}" == darwin* ]]; then
    install_deps_macos
  else
    warn "unknown OS; install ripgrep, fd and lazygit manually"
  fi
}

main() {
  local with_deps=0
  case "${1:-}" in
    "") ;;
    --with-deps) with_deps=1 ;;
    -h|--help) usage; return 0 ;;
    *) usage >&2; return 2 ;;
  esac

  printf '\n  Neovim config installer\n  =======================\n\n'
  check_nvim

  if backup_config; then
    clone_config
  else
    info "using existing config directory"
  fi

  if (( with_deps )); then
    install_deps
  fi

  printf '\n'
  info "done; run 'nvim' to start and let lazy.nvim install plugins"
}

main "$@"
