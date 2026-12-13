# Neovim 配置重构需求

## 1. 目标
将现有 Neovim 配置整理成一套以 Neovim 0.12+ 原生能力为基础、可以长期维护和快速部署的个人开发环境。
本次重构不是重新设计一套编辑器，而是把已有配置迁移到更清晰、可升级的结构中。

## 2. 基线与仓库关系
- 实际使用的配置基线：[weynechen/lazyvim](https://github.com/weynechen/lazyvim)
- 本次代码提交目标：[weynechen/nvim](https://github.com/weynechen/nvim)
- LazyVim 仅用于核对界面和使用习惯。最终架构使用 vim.pack，不依赖 LazyVim 或 lazy.nvim。

## 3. 不可破坏的使用习惯
- 现有快捷键保持不变，除非明确确认后再调整。
- 现有界面风格、布局和常用交互保持不变。
- Leader 键及 Ctrl、Alt 组合键不应因迁移而失效。
- LSP、补全、文件浏览、终端、Git、远程开发和 AI 工作流优先保持可用。
- 变更必须可回退，不能直接覆盖 main。

## 4. 重构原则
### 4.1 优先使用原生能力
- 插件管理使用 vim.pack，使用原生 LSP、补全、代码片段、终端、注释和撤销树。
- 保留有实际功能差异的插件，避免重复实现。
- 本次范围根据仓库所有者补充说明调整。原始需求见提交 811a9c5。

### 4.2 配置职责分离
- init.lua：按顺序加载本地配置及 config 模块。
- lua/core/options.lua：编辑器选项。
- lua/config/keymaps/：用户快捷键。
- lua/core/autocmds.lua：自动命令。
- lua/config/local.lua：机器相关、代理和私有配置，不提交敏感信息。
- lua/config/features.lua 集中管理功能开关。
- lua/features/ 提供可替换的功能入口。
- lua/core/pack.lua 和 lua/plugins/ 负责插件声明与按需加载。
- after/lsp/ 和 after/ftplugin/ 负责语言配置与缓冲区行为。
- nvim-pack-lock.json：插件版本锁定。
- install.sh：跨服务器安装和备份。
- scripts/：静态检查和 smoke test。

### 4.3 配置最小化
1. 删除重复功能，例如多个终端、多个搜索入口或重复的动画插件。
2. 合并可以由 Neovim 原生能力覆盖的插件配置。
3. 保留用户实际使用的功能：代码编辑、LSP、搜索、Git、终端、远程开发、Obsidian 和 AI。
4. 娱乐和低频插件改为显式启用，不能影响核心启动速度。
5. 每次裁剪都记录快捷键和功能影响。

## 5. 多服务器部署
- 支持 Ubuntu、Debian、Arch Linux 和 macOS。
- 默认使用 HTTPS 克隆，不能要求服务器预先配置 SSH key。
- 支持 NVIM_CONFIG_REPO 使用镜像或 fork。
- 支持 NVIM_CONFIG_DIR 指定配置目录。
- 已有非 Git 配置时，自动按时间戳备份。
- 已有 Git 配置时，不覆盖、不移动，直接提示用户。
- 依赖安装必须显式选择，默认安装不能执行 sudo 包管理操作。
- 版本检查统一以 Neovim 0.12+ 为目标。
- 安装失败时返回非零状态并给出明确原因。

示例：
```bash
git clone --branch refactor/lazyvim-aligned https://github.com/weynechen/nvim.git ~/.config/nvim
cd ~/.config/nvim
./install.sh
./install.sh --with-deps
```

## 6. 验收标准
### 功能
- Neovim 可以从干净目录启动。
- vim.pack、用户插件和 nvim-pack-lock.json 能正常加载。
- 原有快捷键逐项核对，没有无意改变。
- 原有界面配置仍然生效。
- LSP、补全、搜索、文件浏览器、终端、Git 和远程开发入口可用。

### 质量
- init.lua、lua/config/*.lua 和插件文件通过 Lua 语法检查。
- 提供不安装插件、不修改用户数据的 smoke test。
- 安装脚本通过 shellcheck 或等效静态检查。
- 至少在 Ubuntu 和 Arch 的干净目录验证安装流程。
- 记录无法在云端验证的项目，不把未验证结果写成已完成。

## 7. 实施阶段
1. 基线确认：读取 weynechen/lazyvim，记录当前配置、快捷键和插件。
2. 启动迁移：切换到原生入口与 vim.pack，确保干净目录可启动。
3. 快捷键兼容：迁移用户快捷键，处理与原生默认键位的冲突。
4. 插件精简：按使用频率和功能重复度逐项裁剪。
5. 部署完善：完善安装、备份、版本检查和多服务器流程。
6. 验证交付：完成静态检查、启动验证、快捷键核对，并提交审阅分支。

实现、检查结果与未验证范围见[迁移记录](../description.md)。
