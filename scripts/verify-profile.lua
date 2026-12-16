-- The integration harness writes an isolated config.local for each profile.
local function verify()
  local flags = require("config.features")
  assert(flags.plugins and not flags.git)
  local inactive = {
    "gitsigns.nvim",
    "diffview.nvim",
    "distant.nvim",
    "neo-tree.nvim",
    "conform.nvim",
    "nvim-lint",
    "friendly-snippets",
    "markdown-preview.nvim",
  }
  for _, p in ipairs(vim.pack.get(inactive)) do
    assert(not p.active, p.spec.name)
  end
  for _, key in ipairs({ " tt", " gg", " Dc", " is" }) do
    assert(not next(vim.fn.maparg(key, "n", false, true)), "disabled key " .. key)
  end
  assert(not vim.o.autocomplete)
  assert(not require("plugins.ui").scroll.enabled)
  vim.bo.filetype = "cpp"
  assert(vim.fn.maparg(" cb", "n", false, true).buffer == 1, "CMake build unavailable")
  assert(vim.v.errmsg == "", vim.v.errmsg)
  io.stderr:write("Server profile OK\n")
end
local ok, err = xpcall(verify, debug.traceback)
if not ok then
  io.stderr:write(err .. "\n")
  vim.cmd("cquit 1")
end
vim.cmd("qa!")
