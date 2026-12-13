local keys = require("core.keys")
local leader = keys.leader
local ai = require("features.ai")
leader("aa", ai.ask, "Ask opencode", { "n", "x" })
leader("as", ai.select, "Opencode actions", { "n", "x" })
leader("at", ai.toggle, "Toggle opencode", { "n", "t" })
require("which-key").add({ { "<leader>a", group = "ai" } })
