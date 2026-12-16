# 如何维护这套 Neovim 配置

目标是升级 Neovim、替换插件或换机器时，尽量只改一个地方。最低版本为 0.12。保留原生的 runtimepath、文件类型、LSP 和包管理机制。

## 从哪里开始改

| 想改什么 | 入口 |
| --- | --- |
| 启动顺序 | `init.lua` 检查版本，`lua/core/init.lua` 按顺序初始化配置 |
| 功能默认值、单机覆盖 | `lua/config/features.lua`、忽略提交的 `lua/config/local.lua` |
| 编辑器选项和公共事件 | `lua/core/options.lua`、`lua/core/autocmds.lua` |
| 快捷键 | `lua/config/keymaps/` 按主题拆分。首页、远程树的局部键表也放在这里 |
| 一个动作的实现 | `lua/features/`，例如 picker、explorer、terminal、format、git、remote |
| 插件来源与加载时机 | `lua/core/pack.lua`。所有版本记录在 `nvim-pack-lock.json` |
| 插件参数、主题及界面 | `lua/plugins/`，远程树数据源在 `lua/neo-tree/sources/distant/` |
| 语言服务 | `lua/plugins/lsp.lua` 决定启用哪些工具。`after/lsp/<服务器名>.lua` 覆盖 nvim-lspconfig 默认值 |
| 文件类型 | `after/ftplugin/<文件类型>.lua` 绑定当前缓冲区。语言键表在 `lua/config/keymaps/languages.lua` |
| 排查本机缺少的工具 | `:checkhealth core`、`:checkhealth vim.lsp`、`:checkhealth vim.deprecated` |

## 机器差异

先复制 `lua/config/local.lua.example`。代理、路径可在文件中直接设置，返回表只包含需要覆盖的布尔值。例如以下服务器配置仍可使用 LSP、搜索、Git、终端和文件浏览。

```lua
return {
  remote = false,
  animations = false,
}
```

| 开关 | 默认值 | 影响 |
| --- | --- | --- |
| plugins | true | false 时整段跳过 vim.pack，保留基础编辑、内置撤销树、原生补全和终端。此模式也跳过 Mason 和 nvim-lspconfig |
| completion、snippets | true | 关闭 completion 也会关闭片段选择器。单独关闭 snippets 仍保留 LSP 原生片段 |
| parsers | true | 启动时在后台补装缺少的常用 Tree-sitter 解析器，列表在 `lua/plugins/editor.lua`。缺少 Tree-sitter CLI 或 C 编译器时只提示一次 |
| git、terminal、remote | true | 分别控制对应工作流。关闭 terminal 停用项目 shell 键位，其他插件仍可使用自己的终端 |
| animations | true | 控制 Snacks 动画和滚动 |
| usage | true | 统计插件使用次数，见下文「插件使用统计」 |
| formatters、lint | true | 关闭 formatters 时改用原生 LSP 格式化。关闭 lint 停止外部 ShellCheck 诊断 |
| entertainment、markdown_preview | false | 分别启用娱乐插件、浏览器 Markdown 预览 |

旧版只设置 `vim.g` 或 `vim.env` 的 local.lua 仍可用。未知名称和非布尔值在启动时会报错。修改后重新启动。使用 `NVIM_NO_PLUGINS=1 nvim` 可临时进入无插件模式。

**下载与激活是两步。** 首次调用 vim.pack 时，Neovim 会恢复锁文件里的全部插件。单项开关控制加载、事件和键位，不能避免锁定仓库的首次下载。插件模式使用同一份锁，避免各机器各自生成大部分版本记录。显式打开娱乐功能会增加本地锁条目。无插件模式完全跳过包恢复。

## 插件使用统计

`lua/core/usage.lua` 记录两类事件，退出时把本次会话的增量合并进 `stdpath("state")/plugin-usage.json`，多个会话同时运行也能正确累加。

- **快捷键**：`core.keys` 的 `map` 和 `buffer` 会包装 rhs。函数 rhs 执行时临时挂一个 Lua 调用钩子，遇到第一个来自 `pack/core/opt/<插件>/` 的调用帧就记到该插件并立即卸下钩子。只记第一个插件，是为了只计入快捷键直接调用的插件，不把它顺带触发的自动命令也算进去。`<cmd>X<cr>` 形式的 rhs 改为执行同一条命令的函数，并按命令归属计数。其他按键序列保持原样，不计数。
- **命令**：`CmdlineLeave` 解析命令行，只记录大写开头的用户命令。命令归属由其 Lua 回调的源文件，或 Vimscript 命令的脚本路径决定。

`:PluginUsage` 列出 `vim.pack.get()` 中从未被计数的插件、各插件计数和各动作计数。插件自带的默认键位（如 nvim-surround 的 `ys`）和只靠自动命令工作的插件不会被计数。

## 改键与替换实现

- 给全局键使用 `require("core.keys").map` 或 `.leader`，不必在不同模块里各自拼接 Leader。相同模式的重复注册会报错，包括 visual 和 select 的重叠。内置映射、插件自行注册的默认键和不同终端发送的等价键码需另行检查。
- 缓冲区键用 `.buffer` 区分 ft 和 lsp。LSP 客户端重复附加时避免重复登记，最后一个客户端断开时清理。文件类型通过 `undo_ftplugin` 清理。缓冲区键可以覆盖同名全局键，例如 LSP 下 Ctrl+k 显示签名。
- 举例来说，Ctrl+p、空格 ff、首页 f 都通过 `features.picker` 打开文件。更换搜索实现时先保持 `open(source, opts)`、`files()` 等入口稳定，在功能模块适配新 API，再调整插件声明和参数。Snacks 的首页、终端工具和第三方插件选择器仍各有依赖，替换搜索时可逐项迁移。
- 直接调用原生命令的键无需额外封装。某个插件独有的键如 Flash、Bufferline 仍在对应键表中直接使用插件接口。
- 新增语言时优先使用 nvim-lspconfig 的服务器定义，仅在有差异时添加 `after/lsp/` 文件。完全自定义的服务器可在顶层 `lsp/` 定义。需要额外命令时通过 FileType 或 CmdUndefined 加载插件，尽量避免启动时执行安装器或启动外部进程。

## 版本与回退

1. 用 `:lua vim.pack.update({'插件名'})` 预览单项升级，审查变更后再接受。更新解析器时另行执行 `:TSUpdate`。
2. 检查 `git diff -- nvim-pack-lock.json`，运行 README 中的离线和联网检查。集成测试会比较启动前后的锁文件。插件锁不包括 Mason 下载的二进制程序、解析器、Node 依赖或外部服务。
3. 回退时切换至已知可用的代码与锁文件，启动后执行 `:lua vim.pack.update(nil, {target='lockfile'})`，确认同步并重启。已安装仓库不会仅因切换 Git 分支而自动降级。优先用独立的 NVIM_APPNAME 试用。
4. GitHub Actions 对 0.12.0、stable 和 nightly 运行同一组脚本。推送及 PR 时触发，工作流进入默认分支后才可按周巡检。Nightly 出现警告时先查看 `:checkhealth vim.deprecated`，区分本地调用和第三方依赖。
