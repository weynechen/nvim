#!/usr/bin/env bash
set -Eeuo pipefail

# Syntax/load smoke test. Does not install plugins or modify user data.
repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

command -v nvim >/dev/null 2>&1 || {
  echo "nvim not found" >&2
  exit 1
}

nvim --headless -u NONE \
  -c "luafile init.lua" \
  -c "qa!"

echo "Neovim configuration entrypoint loaded successfully."
