# 原生迁移与快捷键核对

使用习惯取自 [weynechen/lazyvim 的 c02d059](https://github.com/weynechen/lazyvim/tree/c02d059f2b4a097dc1b734ec82e7a0e8d274449c)，另核对了 [nvim 的 811a9c5](https://github.com/weynechen/nvim/tree/811a9c5561e44515fe29897190c23b6504b5277c) 中的显式映射。基线的用户键位文件只额外定义了 `Space h`。已保留该键、猫咪首页、VS Code 主题、光标行和 Flash 高亮、Bufferline 颜色、5 MiB 大文件阈值、30 列侧栏、Markdown 与 Mermaid 尺寸策略、fcitx5、四空格缩进和手动格式化。基线衍生文件的授权见 [Apache 2.0](docs/lazyvim-baseline-LICENSE)。

## 架构取舍

| 之前 | 当前实现和影响 |
| --- | --- |
| LazyVim、lazy.nvim、Extras | `init.lua` 依次加载本地设置、选项、`vim.pack`、事件和键位。插件以原生锁文件锁定。首页 l、x 分别进入 Packages 和 Mason，Space l、L 打开插件列表和 Neovim 新闻。旧管理命令已移除。 |
| nvim-cmp、Blink、LuaSnip | 使用 autocomplete、vim.lsp.completion 和 vim.snippet，支持 LSP 返回的片段。候选排序、菜单外观和命令行补全由 Neovim 决定，用 Space is 选择 friendly-snippets 条目，由原生片段引擎展开。部分 VS Code 专用语法可能不兼容。 |
| 多套 LSP、格式化和诊断管线 | nvim-lspconfig 只提供服务器定义，Mason 管理外部工具。通过 vim.lsp.config 和 enable 启动已有程序，使用原生诊断和代码操作。Conform 提供可选外部格式化，nvim-lint 按需使用 ShellCheck。ty 取代 Pyright，禁用重复的 CMake 和 Markdown lint。Marksman 对超过 200 个已跟踪 Markdown 文件的项目跳过索引，可用 .marksman.toml 强制开启或 .nomarksman 关闭。 |
| Comment.nvim、ts-comments、undotree、ToggleTerm | 使用原生 gc、内置 nvim.undotree、终端缓冲区和 jobstart。每个项目复用自己的 shell。Snacks 仍为 OpenCode 和 LazyGit 提供界面。 |
| Telescope、Spectre、多个文件树 | Snacks 负责搜索、本地浏览和选择，grug-far 提供跨文件替换。Oil 保留可编辑目录，Neo-tree 只服务 Distant。 |
| 独立 LazyGit 和 blame 插件 | Snacks 调用 lazygit，Gitsigns 提供行归属，Diffview 与 Octo 按命令加载。 |
| Alpha、Gruvbox、重复通知、缩进、滚动和光标动画 | 使用基线的 Snacks、Noice、Lualine、VS Code 和 Bufferline。取消旧装饰插件；未迁移的低频功能包括 bqf 预览、彩虹括号和独立色值预览。 |
| 娱乐插件 | 默认不加载。local.lua 设置 `vim.g.enable_fun = true` 后启用 duck、cellular-automaton、zone。首次启用会扩展本地插件锁。dd、dk、da、dc 和 fml、fmg、fz 前缀均为 Space。开启时 dc、dk 优先给 duck，调试可用 dC。 |

## 键位

下表中 `空格` 表示 Leader。大小写有区别。Ctrl+Shift、Ctrl+数字、Ctrl+Tab 和 Alt 是否可区分取决于终端键盘协议。

| 范围 | 已保留的入口 |
| --- | --- |
| 文件、编辑 | Ctrl+s 保存，Ctrl+q 退出，Ctrl+n 新建，Ctrl+p 文件，Ctrl+Shift+p 命令，Ctrl+Shift+f 全局搜索，Ctrl+Shift+e Oil，Ctrl+g 符号，Ctrl+f 查找，Ctrl+z / Ctrl+Shift+z 撤销和重做，Ctrl+/ 注释，Ctrl+a 全选，Ctrl+d 选词，Ctrl+Shift+l 修改匹配项 |
| 行和窗口 | Alt+上下或 j/k 移行，Alt+Shift+上下复制行。Ctrl+反斜杠竖分屏，加 Shift 横分屏。Ctrl+h/j/k/l 切换窗口。Ctrl+h 原先被定义两次，保留最终左移行为。Ctrl+Tab、Ctrl+Shift+Tab、Ctrl+1 至 5 切换缓冲区 |
| 补全、LSP | Ctrl+Space 触发，Ctrl+j/k 和 Tab/Shift+Tab 选择，片段跳转优先。Ctrl+b/f 滚动预览，Ctrl+e 原生取消，回车确认。gd、gD、gi、gI、gr、K、F2、空格 rn、ca、cf。LSP 缓冲区的 Ctrl+k 提示签名，Python 下空格 rp 重启 ty，Rust 下跳到父模块 |
| 首页、搜索、终端 | 空格 h 首页，e 和竖线浏览，ff、fg、fr、sg、斜杠搜索，sr、sw、sf 替换，tt 或 Ctrl+反引号切换终端，ft、fT 分别使用项目目录和当前目录 |
| Git | 空格 gg、gf、gb、gB、gd、gh、gH、gq、gpr、gpc、gis、gic。gd 保留 Diffview，gb 切换行归属，gf 打开文件历史 |
| 远程和 AI | 空格 Dc、Dl、Do、Ds、Dw、Db 分别连接、启动、打开、shell、工作目录、远程树。aa、as、at 提问、选动作、切换 OpenCode |
| 笔记 | 空格 on、oo、os、oq、ot、oy、ob、ol、od、ov。op、owp 打开个人和工作计划，ok、opk、owk 打开库内 Markdown 看板文件 |
| 导航和会话 | s、S、操作符模式 r、R 使用 Flash。空格 ha、hh、h1 至 h4、hp、hn 使用 Harpoon。qs、ql、qS、qd 管理会话。u 撤销树，tw 专注，z、Z 禅模式和缩放，xx、xX、xs、cs、xl、xq 使用 Trouble |
| 调试、语言 | F5、F10、F11、F12，空格 db、dB、dl、dr、du、dc、dq。Rust、Cargo、Go、C++、CMake、TypeScript 的 44 个文件类型映射见 [languages.lua](lua/config/keymaps/languages.lua) |

旧分支显式键与框架默认键冲突时优先显式操作。没有为所有 LazyVim 内部命令、可选 Extras 或插件私有键提供兼容层。

## 长期维护版补充

恢复了前一版裁剪的 Conform、nvim-lint、Tree-sitter 文本对象、自动闭合标签、SchemaStore、lazydev、friendly-snippets、nvim-surround 和可选 Markdown 浏览器预览。lazydev 只增强 Lua 语言服务，配置仍通过 vim.pack 启动。保留可视模式 S 给 Flash，Surround 的普通模式键为 ys、cs、ds。详见[架构与功能开关](docs/architecture.md)。

## 验证范围

- Debian 13 的独立 HOME 中，Neovim 0.12.0 从空目录经 HTTPS 安装插件。0.12.0、0.13.0 和 0.14 Nightly 均加载同一份锁，核对 52 个插件修订、152 个全局映射和 44 个文件类型映射。计数反映映射存在性，额外断言覆盖部分冲突键、主题、侧栏、撤销树、终端复用和模拟远程目录。
- 三版均验证完整、精简服务器和无插件配置。当前 Nightly 在 Bufferline 中报告 vim.F.if_nil 弃用，尚未影响启动。
- 0.12.0 终端测试确认首页、主题、Noice、30 列文件浏览器和文件搜索。临时 Python 项目连接 ty，检查 11 个 LSP 键位并从字符串成员补全中取得 upper。分别打开 Go、Rust、Cargo.toml、C++ 和 TypeScript 文件。
- Ubuntu 24.04 和 Arch Linux 隔离容器使用 Neovim 0.12.0、Git 和本地镜像测试安装。覆盖含空格的路径、原目录备份、已有 Git 仓库和 worktree、失败克隆、旧版本拒绝。ShellCheck 和离线 smoke test 通过。
- 尚未实测 macOS、各系统的 --with-deps、真实 SSH/Distant 会话、OpenCode 请求、GitHub 写操作、外部 Obsidian 应用、调试适配器、Mermaid 图片显示及所有物理键盘组合。
