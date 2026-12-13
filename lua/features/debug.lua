-- DAP and its UI are loaded together on the first debug action.
local M = {}
function M.run(action)
  require("plugins.debug")[action]()
end
function M.conditional()
  require("plugins.debug").set_breakpoint(vim.fn.input("Condition: "))
end
function M.logpoint()
  require("plugins.debug").set_breakpoint(nil, nil, vim.fn.input("Log point: "))
end
function M.repl()
  require("plugins.debug").repl.open()
end
function M.toggle()
  require("plugins.debug")
  require("dapui").toggle()
end
function M.evaluate()
  require("plugins.debug")
  require("dapui").eval()
end
function M.rust()
  require("plugins.debug")
  vim.cmd("RustLsp debuggables")
end
return M
