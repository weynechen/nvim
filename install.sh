#!/usr/bin/env bash
set -Eeuo pipefail

repo=${NVIM_CONFIG_REPO:-https://github.com/weynechen/nvim.git}
target=${NVIM_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/nvim}
branch=${NVIM_CONFIG_BRANCH:-}
if [[ -z "$branch" && -z "${NVIM_CONFIG_REPO:-}" ]]; then
  branch=refactor/lazyvim-aligned
fi

fail() { printf 'Installation failed: %s\n' "$*" >&2; exit 1; }
usage() {
  echo 'Usage: ./install.sh [--with-deps]'
  echo 'Override NVIM_CONFIG_DIR, NVIM_CONFIG_REPO or NVIM_CONFIG_BRANCH as needed.'
}
deps() {
  local elevate=()
  if [[ $OSTYPE == darwin* ]]; then
    command -v brew >/dev/null || fail "Homebrew is required for --with-deps"
    brew install git ripgrep fd lazygit tree-sitter-cli
    return
  fi
  if (( EUID != 0 )); then
    command -v sudo >/dev/null || fail "sudo is required for --with-deps"
    elevate=(sudo)
  fi
  if [[ -f /etc/arch-release ]]; then
    ${elevate[@]+"${elevate[@]}"} pacman -S --needed --noconfirm git ripgrep fd lazygit tree-sitter-cli base-devel
  elif [[ -f /etc/debian_version ]]; then
    ${elevate[@]+"${elevate[@]}"} apt-get update
    ${elevate[@]+"${elevate[@]}"} apt-get install -y git ripgrep fd-find build-essential curl unzip
    echo 'Install lazygit and tree-sitter CLI separately if missing.'
  else
    fail "unsupported package manager"
  fi
}

(( $# <= 1 )) || { usage >&2; exit 2; }
case "${1:-}" in
  --with-deps) deps ;;
  -h|--help) usage; exit 0 ;;
  "") ;;
  *) usage >&2; exit 2 ;;
esac
command -v nvim >/dev/null || fail "install Neovim 0.12+ first"
version=$(nvim --version) || fail "cannot run nvim"
[[ $version =~ ^NVIM\ v([0-9]+)\.([0-9]+)\. ]] || fail "cannot parse Neovim version"
(( BASH_REMATCH[1] > 0 || BASH_REMATCH[2] >= 12 )) || fail "Neovim 0.12+ required"
command -v git >/dev/null || fail "Git is required"

while [[ $target == */ && $target != / ]]; do target=${target%/}; done
[[ $target == /* ]] || target=$PWD/$target
[[ ! -L $target ]] || fail "leaving symlink untouched: $target"
[[ ! -e $target || -d $target ]] || fail "not a directory: $target"
mkdir -p "$(dirname "$target")"
if [[ -d $target ]]; then
  target=$(cd "$target" && pwd -P)
  [[ $target != / && $target != "$HOME" ]] || fail "unsafe configuration directory"
  if [[ -e $target/.git || -L $target/.git ]] || git -C "$target" rev-parse --git-dir >/dev/null 2>&1; then
    echo "Existing Git configuration left untouched: $target"
    exit 0
  fi
fi

stage=$(mktemp -d "$target.install.XXXXXXXX")
backup=
cleanup() {
  if [[ -n $backup && -d $backup && ! -e $target ]]; then
    mv "$backup" "$target" || echo "Restore manually from $backup" >&2
  fi
  rm -rf "$stage"
}
trap cleanup EXIT
args=()
if [[ -n $branch ]]; then args=(--branch "$branch"); fi
git clone ${args[@]+"${args[@]}"} -- "$repo" "$stage/config" || fail "clone failed, check repository and branch"
[[ -f $stage/config/init.lua ]] || fail "missing init.lua in repository"
if [[ -d $target ]]; then
  backup=$target.backup.$(date +%Y%m%d-%H%M%S)
  [[ ! -e $backup && ! -L $backup ]] || fail "backup already exists: $backup"
  mv "$target" "$backup" || fail "cannot back up $target"
  echo "Backed up to $backup"
fi
mv "$stage/config" "$target" || fail "cannot install into $target"
echo "Installed in $target. Start Neovim to install plugins with vim.pack."
