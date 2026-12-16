return {
  project = function()
    Snacks.explorer({ cwd = require("core.root")() })
  end,
  cwd = function()
    Snacks.explorer()
  end,
  edit = function()
    vim.cmd("Oil")
  end,
}
