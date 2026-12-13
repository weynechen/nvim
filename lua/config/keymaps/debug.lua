local dap = require("features.debug")
local keys = require("core.keys")
local map = keys.map
local leader = keys.leader
for key, action in pairs({
  ["<F5>"] = "continue",
  ["<F10>"] = "step_over",
  ["<F11>"] = "step_into",
  ["<F12>"] = "step_out",
  ["<leader>db"] = "toggle_breakpoint",
  ["<leader>dC"] = "run_to_cursor",
  ["<leader>dc"] = "run_to_cursor",
  ["<leader>dq"] = "terminate",
  ["<leader>dt"] = "terminate",
  ["<leader>di"] = "step_into",
  ["<leader>do"] = "step_out",
  ["<leader>dO"] = "step_over",
  ["<leader>dP"] = "pause",
  ["<leader>dg"] = "goto_",
  ["<leader>dj"] = "down",
  ["<leader>dk"] = "up",
}) do
  if not (require("config.features").entertainment and (key == "<leader>dc" or key == "<leader>dk")) then
    map("n", key, function()
      dap.run(action)
    end, { desc = "Debug " .. action })
  end
end
leader("dB", dap.conditional, "Conditional breakpoint")
leader("dl", dap.logpoint, "Log point")
leader("dr", dap.repl, "Debug REPL")
leader("du", dap.toggle, "Debug UI")
leader("de", dap.evaluate, "Evaluate", { "n", "x" })
