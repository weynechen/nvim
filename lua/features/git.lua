return {
  signs = require("gitsigns"),
  history = function()
    Snacks.lazygit.log_file()
  end,
  open = function(opts)
    Snacks.lazygit(opts)
  end,
  browse = function(opts)
    Snacks.gitbrowse(opts)
  end,
}
