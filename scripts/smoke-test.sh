#!/usr/bin/env bash
set -Eeuo pipefail

# Parse the entrypoint without bootstrapping lazy.nvim or changing user data.
repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

command -v nvim >/dev/null 2>&1 || {
  echo "nvim not found" >&2
  exit 1
}

nvim --headless -u NONE \
  -c 'lua assert(loadfile("init.lua"))' \
  -c 'qa!'

echo "Neovim configuration entrypoint syntax is valid."
