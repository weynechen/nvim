vim.pack.add({
  "https://github.com/nvim-neotest/nvim-nio",
  "https://github.com/mfussenegger/nvim-dap",
  "https://github.com/rcarriga/nvim-dap-ui",
  "https://github.com/leoluz/nvim-dap-go",
  "https://github.com/mfussenegger/nvim-dap-python",
}, { confirm = false })
local dap = require("dap")
local ui = require("dapui")
ui.setup()
require("dap-go").setup()
require("dap-python").setup("debugpy-adapter")
dap.adapters.codelldb = {
  type = "server",
  port = "${port}",
  executable = { command = "codelldb", args = { "--port", "${port}" } },
}
for _, language in ipairs({ "rust", "c", "cpp" }) do
  dap.configurations[language] = {
    {
      name = "Launch executable",
      type = "codelldb",
      request = "launch",
      cwd = "${workspaceFolder}",
      program = function()
        return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/", "file")
      end,
    },
  }
end
dap.listeners.after.event_initialized.user = function()
  ui.open()
end
dap.listeners.before.event_terminated.user = function()
  ui.close()
end
dap.listeners.before.event_exited.user = function()
  ui.close()
end
return dap
