local M = {}
local features = require("config.features")
function M.rust(map)
  if features.debug then
    map("rd", require("features.debug").rust, "Rust debuggables")
  end
  map("rr", "<cmd>RustLsp runnables<CR>", "Rust runnables")
  map("rt", "<cmd>RustLsp testables<CR>", "Rust testables")
  map("re", "<cmd>RustLsp expandMacro<CR>", "Expand macro")
  map("rc", "<cmd>RustLsp openCargo<CR>", "Open Cargo.toml")
  map("rp", "<cmd>RustLsp parentModule<CR>", "Parent module")
  map("rj", "<cmd>RustLsp joinLines<CR>", "Join lines")
  map("rh", "<cmd>RustLsp hover actions<CR>", "Hover actions")
end

function M.toml(map, buf)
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
end

function M.go(map)
  map("gr", "<cmd>GoRun<CR>", "Go run")
  map("gt", "<cmd>GoTest<CR>", "Go test")
  map("gtf", "<cmd>GoTestFunc<CR>", "Go test func")
  map("gc", "<cmd>GoCoverage<CR>", "Go coverage")
  map("gi", "<cmd>GoImports<CR>", "Go imports")
  map("ge", "<cmd>GoIfErr<CR>", "Go if err")
  map("gs", "<cmd>GoFillStruct<CR>", "Fill struct")
  map("ga", "<cmd>GoAddTag<CR>", "Add tags")
end

function M.clang(map)
  map("lh", "<cmd>ClangdSwitchSourceHeader<CR>", "Switch header/source")
  map("lt", "<cmd>ClangdTypeHierarchy<CR>", "Type hierarchy")
  map("lm", "<cmd>ClangdMemoryUsage<CR>", "Memory usage")
  map("la", "<cmd>ClangdAST<CR>", "Show AST")
end

function M.cmake(map)
  map("cg", "<cmd>CMakeGenerate<CR>", "CMake generate")
  map("cb", "<cmd>CMakeBuild<CR>", "CMake build")
  map("cr", "<cmd>CMakeRun<CR>", "CMake run")
  if features.debug then
    map("cd", "<cmd>CMakeDebug<CR>", "CMake debug")
  end
  map("cy", "<cmd>CMakeSelectBuildType<CR>", "Select build type")
  map("ct", "<cmd>CMakeSelectBuildTarget<CR>", "Select target")
  map("cl", "<cmd>CMakeSelectLaunchTarget<CR>", "Select launch target")
  map("co", "<cmd>CMakeOpenExecutor<CR>", "Open CMake console")
  map("cc", "<cmd>CMakeCloseExecutor<CR>", "Close CMake console")
end

local function action(kind)
  return function()
    vim.lsp.buf.code_action({ apply = true, context = { only = { kind }, diagnostics = {} } })
  end
end

function M.typescript(map)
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
end

function M.attach(...)
  if not features.plugins then
    return
  end
  local buf = vim.api.nvim_get_current_buf()
  local function bind(lhs, rhs, desc)
    require("core.keys").buffer("ft", buf, "<leader>" .. lhs, rhs, desc)
  end
  for _, name in ipairs({ ... }) do
    M[name](bind, buf)
  end
  local cleanup = [[call v:lua.require'core.keys'.clear("ft",bufnr())]]
  vim.b.undo_ftplugin = cleanup .. (vim.b.undo_ftplugin and " | " .. vim.b.undo_ftplugin or "")
end
return M
