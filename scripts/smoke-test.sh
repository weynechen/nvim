#!/usr/bin/env bash
set -Eeuo pipefail
repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"
command -v nvim >/dev/null 2>&1 || { echo "nvim not found" >&2; exit 1; }
nvim --headless -u NONE -c 'lua assert(loadfile("init.lua"))' -c 'qa!'
echo "Neovim LazyVim entrypoint syntax is valid."
