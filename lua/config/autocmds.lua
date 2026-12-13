local group = vim.api.nvim_create_augroup("UserLanguageKeys", { clear = true })
local function bindings(pattern, callback)
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = pattern,
    callback = function(event)
      callback(function(lhs, rhs, desc)
        vim.keymap.set("n", "<leader>" .. lhs, rhs, { buffer = event.buf, desc = desc })
      end, event.buf)
    end,
  })
end

bindings("rust", function(map)
  map("rd", "<cmd>RustLsp debuggables<CR>", "Rust debuggables")
  map("rr", "<cmd>RustLsp runnables<CR>", "Rust runnables")
  map("rt", "<cmd>RustLsp testables<CR>", "Rust testables")
  map("re", "<cmd>RustLsp expandMacro<CR>", "Expand macro")
  map("rc", "<cmd>RustLsp openCargo<CR>", "Open Cargo.toml")
  map("rp", "<cmd>RustLsp parentModule<CR>", "Parent module")
  map("rj", "<cmd>RustLsp joinLines<CR>", "Join lines")
  map("rh", "<cmd>RustLsp hover actions<CR>", "Hover actions")
end)

bindings("toml", function(map, buf)
  if vim.fs.basename(vim.api.nvim_buf_get_name(buf)) ~= "Cargo.toml" then
    return
  end
  local crates = require("crates")
  map("ct", crates.toggle, "Toggle crates")
  map("cr", crates.reload, "Reload crates")
  map("cv", crates.show_versions_popup, "Show versions")
  map("cf", crates.show_features_popup, "Show features")
  map("cd", crates.show_dependencies_popup, "Show deps")
  map("cu", crates.update_crate, "Update crate")
  map("cU", crates.upgrade_crate, "Upgrade crate")
  map("cA", crates.upgrade_all_crates, "Upgrade all")
end)

bindings("go", function(map)
  map("gr", "<cmd>GoRun<CR>", "Go run")
  map("gt", "<cmd>GoTest<CR>", "Go test")
  map("gtf", "<cmd>GoTestFunc<CR>", "Go test func")
  map("gc", "<cmd>GoCoverage<CR>", "Go coverage")
  map("gi", "<cmd>GoImports<CR>", "Go imports")
  map("ge", "<cmd>GoIfErr<CR>", "Go if err")
  map("gs", "<cmd>GoFillStruct<CR>", "Fill struct")
  map("ga", "<cmd>GoAddTag<CR>", "Add tags")
end)

bindings({ "c", "cpp" }, function(map)
  map("lh", "<cmd>ClangdSwitchSourceHeader<CR>", "Switch header/source")
  map("lt", "<cmd>ClangdTypeHierarchy<CR>", "Type hierarchy")
  map("lm", "<cmd>ClangdMemoryUsage<CR>", "Memory usage")
  map("la", "<cmd>ClangdAST<CR>", "Show AST")
end)

bindings({ "c", "cpp", "cmake" }, function(map)
  map("cg", "<cmd>CMakeGenerate<CR>", "CMake generate")
  map("cb", "<cmd>CMakeBuild<CR>", "CMake build")
  map("cr", "<cmd>CMakeRun<CR>", "CMake run")
  map("cd", "<cmd>CMakeDebug<CR>", "CMake debug")
  map("cy", "<cmd>CMakeSelectBuildType<CR>", "Select build type")
  map("ct", "<cmd>CMakeSelectBuildTarget<CR>", "Select target")
  map("cl", "<cmd>CMakeSelectLaunchTarget<CR>", "Select launch target")
  map("co", "<cmd>CMakeOpenExecutor<CR>", "Open CMake console")
  map("cc", "<cmd>CMakeCloseExecutor<CR>", "Close CMake console")
end)

local function action(kind)
  return function()
    vim.lsp.buf.code_action({ apply = true, context = { only = { kind }, diagnostics = {} } })
  end
end

bindings({ "typescript", "typescriptreact", "javascript", "javascriptreact" }, function(map)
  map("jo", action("source.organizeImports"), "Organize imports")
  map("js", action("source.sortImports.ts"), "Sort imports")
  map("jr", action("source.removeUnused.ts"), "Remove unused imports")
  map("jf", action("source.fixAll.ts"), "Fix all")
  map("ja", action("source.addMissingImports.ts"), "Add missing imports")
  map("jd", function()
    local params = vim.lsp.util.make_position_params(0, "utf-16")
    vim.lsp.buf_request(0, "workspace/executeCommand", {
      command = "typescript.goToSourceDefinition",
      arguments = { params.textDocument.uri, params.position },
    }, function(err, result)
      if not err and result and result[1] then
        vim.lsp.util.show_document(result[1], "utf-16", { focus = true })
      end
    end)
  end, "Source definition")
  map("jR", Snacks.rename.rename_file, "Rename file")
end)

-- 终端窗口尺寸变化时实时更新限制
-- (已渲染的图片会在下次滚动/重绘/悬停时自动套用新尺寸)
vim.api.nvim_create_autocmd("VimResized", {
  group = group,
  callback = function()
    local ok, snacks = pcall(require, "snacks")
    if ok and snacks and snacks.image and snacks.image.config and snacks.image.config.doc then
      local limits = require("config.image_limits")()
      snacks.image.config.doc.max_width = limits.max_width
      snacks.image.config.doc.max_height = limits.max_height
    end
  end,
})
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(event)
    local client = assert(vim.lsp.get_client_by_id(event.data.client_id))
    local buf = event.buf
    if client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end
    if client:supports_method("textDocument/completion", buf) then
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
      vim.bo[buf].complete = "o,.^10,w^5,b^5"
    end
    local function bind(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
    end
    local lsp = vim.lsp.buf
    bind("gd", lsp.definition, "Goto definition")
    bind("gD", lsp.declaration, "Goto declaration")
    bind("gr", lsp.references, "Goto references")
    bind("gi", lsp.implementation, "Implementation")
    bind("gI", lsp.implementation, "Implementation")
    bind("gy", lsp.type_definition, "Type definition")
    bind("K", lsp.hover, "Hover")
    bind("gK", lsp.signature_help, "Signature help")
    bind("<C-k>", lsp.signature_help, "Signature help")
    bind("<F2>", lsp.rename, "Rename")
    bind("<leader>rn", lsp.rename, "Rename")
    if vim.bo[buf].filetype == "python" then
      bind("<leader>rp", "<cmd>lsp restart ty<cr>", "Restart ty")
    end
  end,
})
vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function(ev)
    if
      vim.F.if_nil(vim.b[ev.buf].autoformat, vim.g.autoformat)
      and #vim.lsp.get_clients({ bufnr = ev.buf, method = "textDocument/formatting" }) > 0
    then
      vim.lsp.buf.format({ bufnr = ev.buf })
    end
  end,
})
