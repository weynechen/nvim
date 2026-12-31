return {
  project = function()
    Snacks.explorer({ cwd = require("core.root")() })
  end,
  cwd = function()
    Snacks.explorer()
  end,
}
