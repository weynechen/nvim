#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
export HOME="$scratch" XDG_CONFIG_HOME="$scratch/config" XDG_DATA_HOME="$scratch/data"
export XDG_STATE_HOME="$scratch/state" XDG_CACHE_HOME="$scratch/cache"
export NVIM_APPNAME=nvim
unset NVIM_NO_PLUGINS
mkdir -p "$XDG_CONFIG_HOME/nvim"
cp -R init.lua lua after nvim-pack-lock.json "$XDG_CONFIG_HOME/nvim/"
# Omit machine-local settings even when testing a personal checkout.
if [[ -f $XDG_CONFIG_HOME/nvim/lua/config/local.lua ]]; then
  mv "$XDG_CONFIG_HOME/nvim/lua/config/local.lua" "$scratch/local.lua"
fi
nvim --headless -i NONE '+luafile scripts/verify.lua'
cmp nvim-pack-lock.json "$XDG_CONFIG_HOME/nvim/nvim-pack-lock.json"
cat >"$XDG_CONFIG_HOME/nvim/lua/config/local.lua" <<'LUA'
return {
  git=false, debug=false, ai=false, remote=false, obsidian=false,
  terminal=false, completion=false, animations=false, formatters=false, lint=false,
}
LUA
nvim --headless -i NONE '+luafile scripts/verify-profile.lua'
cmp nvim-pack-lock.json "$XDG_CONFIG_HOME/nvim/nvim-pack-lock.json"
