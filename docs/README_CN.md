# 给 VS Code 用户的 Neovim 配置

[English](../README.md)

这是一份面向 VS Code 转过来的用户的 Neovim 配置。它保留了手指已经熟悉的快捷键（`Ctrl+s`、`Ctrl+p`、`Ctrl+Shift+f`、`Ctrl+/`）、VS Code 深色主题和文件侧栏，其余部分尽量建立在 Neovim 0.12+ 自带的原生能力上。

不依赖 LazyVim、lazy.nvim 或 nvim-cmp。插件由内置的 `vim.pack` 管理，版本锁定在 `nvim-pack-lock.json`，每台机器运行的都是完全相同的版本。

## 特点

- **熟悉的按键**：在 Vim 正常编辑的基础上提供 VS Code 风格快捷键。按 `Space` 稍等，which-key 会列出其余所有按键。
- **原生优先**：补全使用 `autocomplete` 和 `vim.lsp.completion`，片段使用 `vim.snippet`，注释使用内置 `gc`，终端就是普通终端缓冲区。插件越少，Neovim 升级时越不容易坏。
- **常用语言开箱即用**：Python、Go、C/C++、JavaScript/TypeScript、Rust、Lua 和 Markdown。语言服务器通过 Mason 安装，Tree-sitter 解析器在后台自动安装。
- **版本锁定、可复现**：所有插件共用一个锁文件，用 `vim.pack` 更新、审阅和回退。
- **功能逐项开关**：用一个小小的 `local.lua` 按机器关闭 Git、远程编辑、动画、格式化器等，适合轻量服务器。
- **有测试**：CI 在 Neovim 0.12.0、stable 和 nightly 上分别测试完整配置、精简服务器配置和无插件模式。

## 依赖

| 必需 | 可选 |
| --- | --- |
| Neovim 0.12 或更新版本 | [lazygit](https://github.com/jesseduffield/lazygit)，用于 `Space gg` |
| Git | C 编译器和 [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter)，用于自动安装解析器 |
| [ripgrep](https://github.com/BurntSushi/ripgrep) 和 [fd](https://github.com/sharkdp/fd)，用于搜索 | [distant](https://github.com/chipsenkbeil/distant)，用于远程编辑 |
| 终端使用 [Nerd Font](https://www.nerdfonts.com/) 字体 | 支持真彩色的终端，例如 Kitty、WezTerm、Ghostty |

## 不影响现有配置的试用

`NVIM_APPNAME` 会把这份配置的插件、缓存和会话与你现有的 Neovim 完全隔开。

```bash
git clone https://github.com/weynechen/nvim.git ~/.config/nvim-vscode
NVIM_APPNAME=nvim-vscode nvim
```

首次启动会下载锁定版本的插件。直接运行 `nvim` 仍然打开原来的配置。不想要了，删除 `~/.config/nvim-vscode`，以及 `~/.local/share`、`~/.local/state`、`~/.cache` 下的 `nvim-vscode` 目录即可。

## 安装为默认配置

```bash
git clone https://github.com/weynechen/nvim.git nvim-setup
cd nvim-setup
./install.sh              # 克隆到 ~/.config/nvim
./install.sh --with-deps  # 同时安装 git、ripgrep、fd 等工具
```

安装脚本不会覆盖你已有的东西：

- 已有的非 Git 配置会被移到 `nvim.backup.YYYYmmdd-HHMMSS`。
- 已有的 Git 仓库或符号链接保持不动。
- `--with-deps` 支持 Ubuntu/Debian、Arch Linux 和 macOS（Homebrew）。Neovim 本身需要提前装好。
- 用 `NVIM_CONFIG_REPO`、`NVIM_CONFIG_BRANCH`、`NVIM_CONFIG_DIR` 可以安装 fork、其他分支或装到其他目录。

正在用 LazyVim？先把四个 `nvim` 目录（`~/.config`、`~/.local/share`、`~/.local/state`、`~/.cache` 下）改名为 `nvim-lazyvim`，之后用 `NVIM_APPNAME=nvim-lazyvim nvim` 仍可打开旧配置。

## 快捷键

Leader 是 `Space`。`Space sk` 可以搜索所有快捷键。

| 操作 | 按键 |
| --- | --- |
| 保存 / 退出 / 新建文件 | `Ctrl+s` / `Ctrl+q` / `Ctrl+n` |
| 查找文件 / 命令面板 | `Ctrl+p` / `Ctrl+Shift+p` |
| 项目内搜索 / 文件内查找 | `Ctrl+Shift+f` / `Ctrl+f` |
| 切换注释 / 撤销 / 重做 | `Ctrl+/` / `Ctrl+z` / `Ctrl+Shift+z` |
| 移动行 / 复制行 | `Alt+上/下` / `Alt+Shift+上/下` |
| 文件侧栏 / 可编辑目录（Oil） | `Space e` / `Ctrl+Shift+e` |
| 终端 | `` Ctrl+` `` 或 `Space tt` |
| 切换缓冲区 | `Ctrl+Tab`、`Ctrl+1` … `Ctrl+5` |
| 向右 / 向下分屏，窗口间移动 | `Ctrl+\`、`Ctrl+Shift+\`、`Ctrl+h/j/k/l` |
| 跳转定义 / 引用 / 悬浮文档 / 重命名 | `gd` / `gr` / `K` / `F2` |
| 代码操作 / 格式化 | `Space ca` / `Space cf` |
| 屏幕内任意跳转 | `s`（Flash） |
| Lazygit / 差异视图 | `Space gg` / `Space gd` |
| 问题列表 | `Space xx` |

`Ctrl+d` 和 `Ctrl+u` 保持 Vim 的半页滚动。`Ctrl+Shift+…`、`Ctrl+Tab` 这类组合键需要终端能区分它们，例如 Kitty 或 WezTerm。

包括各语言按键在内的完整列表见 [description.md](../description.md)。

## 语言支持

| 语言 | 提供的功能 |
| --- | --- |
| Python | ty（类型检查）和 Ruff（检查、格式化），虚拟环境选择 `Space cv` |
| Go | gopls、go.nvim 辅助命令 |
| C / C++ | clangd 及扩展、CMake 工具 |
| JavaScript / TypeScript | vtsls、自动闭合标签 |
| Rust | 通过 rustaceanvim 使用 rust-analyzer，crates.nvim 管理 `Cargo.toml` |
| Lua | lua-language-server，附带 Neovim API 类型（lazydev） |
| Markdown | 编辑器内渲染，可选浏览器预览和 Mermaid 图片 |

只要语言服务器在 `PATH` 或 Mason 中能找到，就会自动启动。用 `:Mason` 安装，例如：

```vim
:MasonInstall ty ruff gopls clangd vtsls lua-language-server marksman
```

首次启动会在后台安装约 30 种常用语言的 Tree-sitter 解析器。其他语言用 `:TSInstall <语言>` 安装。

## 找出不用的插件

每次使用本配置定义的快捷键，或执行 `:Mason` 这类插件命令，都会给对应的插件计一次数。计数跨会话累计，保存在 `~/.local/state/nvim/plugin-usage.json`。执行 `:PluginUsage` 可以查看从未用过的插件、按使用次数排序的插件，以及背后对应的快捷键和命令。

自动工作的插件始终显示为 0，比如语法高亮、状态栏、自动补全括号，以及只被其他插件调用的依赖库。删除前请自行判断这类插件是否还需要。

## 按机器设置

把 `lua/config/local.lua.example` 复制为 `lua/config/local.lua`。这个文件被 Git 忽略，用来放代理、远程主机和功能开关：

```lua
-- Proxy for downloading plugins (affects only Neovim)
vim.env.https_proxy = "http://127.0.0.1:7890"

-- Return only the features you want to change
return {
  remote = false,
  animations = false,
}
```

| 开关 | 默认 | 控制内容 |
| --- | --- | --- |
| `completion`、`snippets` | 开 | 原生补全和片段选择 |
| `parsers` | 开 | 自动安装 Tree-sitter 解析器 |
| `git`、`terminal`、`remote` | 开 | Git 工具、项目终端、基于 distant 的远程编辑 |
| `formatters`、`lint` | 开 | Conform 格式化器和 nvim-lint；关闭后改用 LSP 格式化 |
| `animations` | 开 | 滚动和界面动画 |
| `usage` | 开 | 为 `:PluginUsage` 统计插件使用次数 |
| `markdown_preview` | 关 | 浏览器 Markdown 预览 |
| `entertainment` | 关 | 娱乐插件 |

离线或应急时不加载任何插件启动：`NVIM_NO_PLUGINS=1 nvim`。

## 日常维护

| 任务 | 命令 |
| --- | --- |
| 查看插件 | `:Packages` |
| 更新插件 | `:lua vim.pack.update()` |
| 按锁文件回退 | `:lua vim.pack.update(nil, { target = 'lockfile' })` |
| 检查本机环境 | `:checkhealth core`、`:checkhealth vim.lsp` |

默认不在保存时格式化。用 `Space uf`（当前缓冲区）或 `Space uF`（全局）切换。

## 目录结构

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

替换插件、增加语言或升级 Neovim 的方法见[架构与维护指南](architecture.md)。

## 开发

```bash
./scripts/smoke-test.sh    # offline, no plugins
./scripts/test-install.sh  # installer behaviour
./scripts/integration.sh   # installs real plugins in a temporary HOME
```

## 致谢

感谢 [Neovim](https://neovim.io/) 以及 `nvim-pack-lock.json` 中每个插件的作者。部分布局和默认设置改编自 [LazyVim](https://github.com/LazyVim/LazyVim)，遵循 [Apache 2.0 许可证](lazyvim-baseline-LICENSE)。
