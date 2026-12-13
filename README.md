# Weyne 的 Neovim 配置

面向 Neovim 0.12+。使用 `vim.pack` 和 `nvim-pack-lock.json`，可独立于 LazyVim 启动。保留 VS Code 深色主题、猫咪首页、灰色非活动标签、30 列文件侧栏和四空格缩进。

## 先隔离试用

需要 Git 和 Neovim 0.12+。首次启动会通过 HTTPS 下载锁定的插件。使用单独的应用名可同时隔离配置、插件、缓存和会话。

```bash
git clone --branch refactor/lazyvim-aligned https://github.com/weynechen/nvim.git "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-native"
NVIM_APPNAME=nvim-native nvim
```

直接执行 `nvim` 即可回到原配置。需要代理时，在第一次启动前将 `lua/config/local.lua.example` 复制为同目录的 `local.lua` 并修改。这个文件已被 Git 忽略。

## 安装为默认配置

```bash
git clone --branch refactor/lazyvim-aligned https://github.com/weynechen/nvim.git nvim-setup
cd nvim-setup
./install.sh
# 如需安装辅助工具，显式执行
./install.sh --with-deps
```

脚本默认安装到 `${XDG_CONFIG_HOME:-$HOME/.config}/nvim`。它先在同级临时目录完成克隆，再将已有非 Git 目录备份为 `nvim.backup.YYYYmmdd-HHMMSS`。已有 Git 仓库或 worktree 会保留并提示，符号链接会拒绝覆盖。直接克隆到配置目录后也可运行脚本检查版本。

- `NVIM_CONFIG_REPO` 指定镜像或 fork，默认跟随该仓库的默认分支。可同时设置 `NVIM_CONFIG_BRANCH`。原仓库在审阅期间默认克隆本分支。
- `NVIM_CONFIG_DIR` 只决定写入位置。要让 Neovim 读取自定义目录，配合设置 `XDG_CONFIG_HOME` 和 `NVIM_APPNAME`。
- 默认不调用系统包管理器。`--with-deps` 支持 Ubuntu、Debian、Arch Linux、macOS Homebrew。Neovim 请预先安装。Debian 系的 `fd` 命令通常叫 `fdfind`，LazyGit 和 Tree-sitter CLI 按需另装。
- 恢复备份时，请先关闭 Neovim，把新目录另行移走，再将备份改回原名。Git 用户也可以切回原分支或提交。

## 按机器选择功能

在 `lua/config/local.lua` 返回 `{ ai = false, debug = false, obsidian = false }` 即可关闭对应入口。正常插件模式仍会恢复整份锁。离线启动可以直接运行 `NVIM_NO_PLUGINS=1 nvim`。

查看[架构和维护指南](docs/architecture.md)了解目录、开关、替换插件和升级回退。运行 `:checkhealth core` 检查本机工具与版本锁。

## 日常使用

Leader 是空格。按空格等候 which-key 提示，或用 `Space sk` 搜索键位。详见[键位、迁移与验收记录](description.md)。

| 任务 | 入口 |
| --- | --- |
| 插件列表、更新、按锁恢复 | `:Packages`、`:lua vim.pack.update()`、`:lua vim.pack.update(nil, { target = 'lockfile' })` |
| 片段、包围操作 | `Space is` 选择 friendly-snippets 片段，原生展开。普通模式 `ys`、`cs`、`ds` 操作括号和引号 |
| 语法跳转 | `]f`、`[f` 跳函数，c 跳类，a 跳参数。需要对应的 Tree-sitter 解析器 |
| 格式化 | `Space cf`，有可用外部格式化器时用 Conform，否则使用 LSP。`Space uf`、`Space uF` 控制保存格式化 |
| 语言服务 | `:Mason` 安装工具，`:checkhealth vim.lsp` 检查连接，`:lsp restart` 重启 |
| 语法解析 | 按需执行 `:TSInstall python rust go cpp typescript`，需要 C 编译器、curl、tar 和 Tree-sitter CLI |
| 搜索、终端、文件浏览 | `Ctrl+p`、`Space tt`、`Space e` |
| Git | `Space gg` 需要 lazygit，Octo 需要已登录的 gh |
| 远程、AI | `Space Dl` 需要兼容 distant.nvim v0.3 的 distant CLI，`Space aa` 需要已配置的 opencode |
| 笔记 | `Space on` 新建，默认库为 `~/vault`，可通过 `vim.g.obsidian_vault` 指定已有目录 |

系统 PATH 和 Mason 中可用的语言服务器会自动启用。按项目选择工具，例如 `:MasonInstall ty ruff lua-language-server clangd vtsls marksman`。Rust 使用 rust-analyzer。调试按需安装 codelldb、debugpy 或 delve。默认关闭保存格式化。浏览器 Markdown 预览可在 local.lua 中启用 `markdown_preview = true`，首次使用前运行 `:call mkdp#util#install()`，再执行 `:MarkdownPreview`。Mermaid 图片预览需要 mmdc、ImageMagick 和支持图片协议的终端。

## 检查

```bash
shellcheck install.sh scripts/*.sh
./scripts/smoke-test.sh
./scripts/test-install.sh
./scripts/integration.sh
```

前两个测试脚本离线运行。最后一个会在临时 HOME 中联网安装真实插件，退出时清理临时目录。它依次检查完整配置和精简服务器配置，用模拟远程目录检查 Distant 文件树，不会连接私人服务器。
