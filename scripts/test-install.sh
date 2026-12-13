#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp" NVIM_CONFIG_REPO="$tmp/mirror" NVIM_CONFIG_DIR="$tmp/test config"
unset NVIM_CONFIG_BRANCH
git init -q "$NVIM_CONFIG_REPO"
cp init.lua nvim-pack-lock.json "$NVIM_CONFIG_REPO"
cp -R lua after scripts "$NVIM_CONFIG_REPO"
if [[ -f $NVIM_CONFIG_REPO/lua/config/local.lua ]]; then mv "$NVIM_CONFIG_REPO/lua/config/local.lua" "$tmp/local.lua"; fi
git -C "$NVIM_CONFIG_REPO" add .
git -C "$NVIM_CONFIG_REPO" -c user.name=test -c user.email=test@example.org commit -qm fixture
./install.sh
"$NVIM_CONFIG_DIR/scripts/smoke-test.sh"
echo custom >"$NVIM_CONFIG_DIR/init.lua"
./install.sh
grep -qx custom "$NVIM_CONFIG_DIR/init.lua"
! compgen -G "$NVIM_CONFIG_DIR.backup.*" >/dev/null || exit 1
export NVIM_CONFIG_DIR="$tmp/old"
mkdir "$NVIM_CONFIG_DIR"
echo old >"$NVIM_CONFIG_DIR/init.lua"
if NVIM_CONFIG_BRANCH=missing ./install.sh; then exit 1; fi
grep -qx old "$NVIM_CONFIG_DIR/init.lua"
./install.sh
grep -qx old "$NVIM_CONFIG_DIR".backup.*/init.lua
[[ -d $NVIM_CONFIG_DIR/.git ]]
export NVIM_CONFIG_DIR="$tmp/worktree"
git -C "$NVIM_CONFIG_REPO" worktree add --detach -q "$NVIM_CONFIG_DIR"
./install.sh
[[ -f $NVIM_CONFIG_DIR/.git ]]
mkdir "$tmp/bin"
printf '#!/bin/sh\necho NVIM v0.11.9\n' >"$tmp/bin/nvim"
chmod +x "$tmp/bin/nvim"
if PATH="$tmp/bin:$PATH" ./install.sh; then exit 1; fi
echo "Installer OK"
