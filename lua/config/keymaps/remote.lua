local leader = require("core.keys").leader
local remote = require("features.remote")
leader("Dc", remote.connect, "Distant connect")
leader("Dl", remote.launch, "Distant launch")
leader("Dw", remote.workspace, "Distant workspace")
leader("Do", remote.open, "Distant open")
leader("Ds", remote.shell, "Distant shell")
leader("Db", remote.browse, "Distant browse")
require("which-key").add({ { "<leader>D", group = "remote" } })
