# Neovim for VS Code users

[中文文档](docs/README_CN.md)

A Neovim configuration for people coming from VS Code. It keeps the shortcuts your fingers already know (`Ctrl+s`, `Ctrl+p`, `Ctrl+Shift+f`, `Ctrl+/`), the VS Code dark theme and a file sidebar, and builds everything else on what Neovim 0.12+ now ships natively.

No LazyVim, no lazy.nvim, no nvim-cmp. Plugins are managed by the built-in `vim.pack` and pinned in `nvim-pack-lock.json`, so every machine runs exactly the same versions.

## Highlights

- **Familiar keys.** VS Code style shortcuts on top of normal Vim editing. Press `Space` and wait, and which-key lists everything else.
- **Native first.** Completion uses `autocomplete` and `vim.lsp.completion`, snippets use `vim.snippet`, commenting uses the built-in `gc`, and the terminal is a plain terminal buffer. Fewer plugins means fewer things that break when Neovim upgrades.
- **Works out of the box for everyday languages.** Python, Go, C/C++, JavaScript/TypeScript, Rust, Lua and Markdown, with language servers from Mason and Tree-sitter parsers installed automatically in the background.
- **Pinned and reproducible.** One lockfile for all plugins. Update, review and roll back with `vim.pack`.
- **One switch per feature.** Turn off Git, remote editing, animations, formatters and more per machine with a small `local.lua`, for example on a lightweight server.
- **Tested.** CI runs on Neovim 0.12.0, stable and nightly for the full config, a trimmed server profile and a no-plugin mode.

## Requirements

| Needed | Optional |
| --- | --- |
| Neovim 0.12 or newer | [lazygit](https://github.com/jesseduffield/lazygit) for `Space gg` |
| Git | C compiler and [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) for automatic parser install |
| [ripgrep](https://github.com/BurntSushi/ripgrep) and [fd](https://github.com/sharkdp/fd) for search | [distant](https://github.com/chipsenkbeil/distant) for remote editing |
| A [Nerd Font](https://www.nerdfonts.com/) in your terminal | A terminal with truecolor, such as Kitty, WezTerm or Ghostty |

## Try it without touching your current setup

`NVIM_APPNAME` keeps this config, its plugins, cache and sessions fully separate from your existing Neovim.

```bash
git clone https://github.com/weynechen/nvim.git ~/.config/nvim-vscode
NVIM_APPNAME=nvim-vscode nvim
```

The first start downloads the pinned plugins. Plain `nvim` still opens your old config. To remove the trial, delete `~/.config/nvim-vscode` and the `nvim-vscode` folders under `~/.local/share`, `~/.local/state` and `~/.cache`.

## Install as your default config

```bash
git clone https://github.com/weynechen/nvim.git nvim-setup
cd nvim-setup
./install.sh              # clone into ~/.config/nvim
./install.sh --with-deps  # also install git, ripgrep, fd and friends
```

The installer never overwrites your work:

- An existing non-Git config is moved to `nvim.backup.YYYYmmdd-HHMMSS`.
- An existing Git repository or a symlink is left untouched.
- `--with-deps` supports Ubuntu/Debian, Arch Linux and macOS (Homebrew). Install Neovim itself beforehand.
- `NVIM_CONFIG_REPO`, `NVIM_CONFIG_BRANCH` and `NVIM_CONFIG_DIR` let you install a fork, a branch or another directory.

Already on LazyVim? Rename your four `nvim` folders (`~/.config`, `~/.local/share`, `~/.local/state`, `~/.cache`) to `nvim-lazyvim` first, and keep running the old setup with `NVIM_APPNAME=nvim-lazyvim nvim`.

## Key bindings

`Space` is the leader. `Space sk` searches all key bindings.

| Action | Key |
| --- | --- |
| Save / quit / new file | `Ctrl+s` / `Ctrl+q` / `Ctrl+n` |
| Find file / command palette | `Ctrl+p` / `Ctrl+Shift+p` |
| Search in project / find in file | `Ctrl+Shift+f` / `Ctrl+f` |
| Toggle comment / undo / redo | `Ctrl+/` / `Ctrl+z` / `Ctrl+Shift+z` |
| Move line / copy line | `Alt+Up/Down` / `Alt+Shift+Up/Down` |
| File sidebar / editable directory (Oil) | `Space e` / `Ctrl+Shift+e` |
| Terminal | `` Ctrl+` `` or `Space tt` |
| Switch buffer | `Ctrl+Tab`, `Ctrl+1` … `Ctrl+5` |
| Split right / below, move between windows | `Ctrl+\`, `Ctrl+Shift+\`, `Ctrl+h/j/k/l` |
| Go to definition / references / hover / rename | `gd` / `gr` / `K` / `F2` |
| Code action / format | `Space ca` / `Space cf` |
| Jump anywhere on screen | `s` (Flash) |
| Lazygit / diff view | `Space gg` / `Space gd` |
| Problems list | `Space xx` |

`Ctrl+d` and `Ctrl+u` keep Vim's half-page scroll. Combinations like `Ctrl+Shift+…` and `Ctrl+Tab` need a terminal that reports them, such as Kitty or WezTerm.

The full list, including per-language keys, is in [description.md](description.md) (Chinese).

## Languages

| Language | What you get |
| --- | --- |
| Python | ty (types) and Ruff (lint, format), virtualenv picker `Space cv` |
| Go | gopls, go.nvim helpers |
| C / C++ | clangd with extensions, CMake tools |
| JavaScript / TypeScript | vtsls, auto-closing tags |
| Rust | rust-analyzer via rustaceanvim, crates.nvim for `Cargo.toml` |
| Lua | lua-language-server with Neovim API types (lazydev) |
| Markdown | in-editor rendering, optional browser preview and Mermaid images |

Language servers are started whenever they are found on your `PATH` or in Mason. Install them with `:Mason`, for example:

```vim
:MasonInstall ty ruff gopls clangd vtsls lua-language-server marksman
```

Tree-sitter parsers for about 30 common languages are installed in the background on first start. Use `:TSInstall <language>` for anything else.

## Finding unused plugins

Every time you use a shortcut defined in this configuration or run a plugin command such as `:Mason`, the plugin it reaches is counted. Counts are kept across sessions in `~/.local/state/nvim/plugin-usage.json`. Run `:PluginUsage` to see plugins that were never used, plugins sorted by use, and the shortcuts and commands behind them.

Plugins that work on their own, such as syntax highlighting, the status line, auto pairs or plugins used only by other plugins, always show zero. Decide on those yourself before removing anything.

## Per-machine settings

Copy `lua/config/local.lua.example` to `lua/config/local.lua`. This file is ignored by Git. Use it for a proxy, remote hosts, and feature switches:

```lua
-- Proxy for downloading plugins (affects only Neovim)
vim.env.https_proxy = "http://127.0.0.1:7890"

-- Return only the features you want to change
return {
  remote = false,
  animations = false,
}
```

| Switch | Default | Controls |
| --- | --- | --- |
| `completion`, `snippets` | on | Native completion and snippet picker |
| `parsers` | on | Automatic Tree-sitter parser install |
| `git`, `terminal`, `remote` | on | Git tools, project terminal, remote editing with distant |
| `formatters`, `lint` | on | Conform formatters and nvim-lint; LSP formatting is used when off |
| `animations` | on | Scroll and UI animations |
| `usage` | on | Plugin usage counts for `:PluginUsage` |
| `markdown_preview` | off | Browser Markdown preview |
| `entertainment` | off | Fun plugins |

For an offline or emergency start without any plugins, run `NVIM_NO_PLUGINS=1 nvim`.

## Daily maintenance

| Task | Command |
| --- | --- |
| List plugins | `:Packages` |
| Update plugins | `:lua vim.pack.update()` |
| Roll back to the lockfile | `:lua vim.pack.update(nil, { target = 'lockfile' })` |
| Check your machine | `:checkhealth core`, `:checkhealth vim.lsp` |

Format on save is off by default. Toggle it with `Space uf` (buffer) or `Space uF` (global).

## Project layout

```text
init.lua                 version check and startup
lua/core/                options, autocmds, plugin loading (vim.pack)
lua/config/features.lua  feature switches
lua/config/keymaps/      key bindings, one file per topic
lua/features/            actions behind the keys
lua/plugins/             plugin settings
after/lsp/               per-server LSP overrides
nvim-pack-lock.json      pinned plugin versions
```

See the [architecture guide](docs/architecture.md) (Chinese) for how to replace a plugin, add a language or upgrade Neovim.

## Development

```bash
./scripts/smoke-test.sh    # offline, no plugins
./scripts/test-install.sh  # installer behaviour
./scripts/integration.sh   # installs real plugins in a temporary HOME
```

## Credits

Built on the work of [Neovim](https://neovim.io/) and the authors of every plugin in `nvim-pack-lock.json`. Parts of the layout and defaults were adapted from [LazyVim](https://github.com/LazyVim/LazyVim), under the [Apache 2.0 license](docs/lazyvim-baseline-LICENSE).
