local notes = require("features.notes")
local keys = require("core.keys")
local map = keys.map
local leader = keys.leader
for key, path in pairs({
  op = "personal/plan.md",
  owp = "work/plan.md",
  ok = "kanban.md",
  opk = "personal/kanban.md",
  owk = "work/kanban.md",
}) do
  map("n", "<leader>" .. key, function()
    notes.edit(path)
  end, { desc = path })
end
for key, cmd in pairs({
  ov = "workspace",
  od = "toggle_checkbox",
  ol = "links",
  ob = "backlinks",
  oy = "yesterday",
  oo = "open",
  oq = "quick_switch",
  on = "new",
  os = "search",
  ot = "today",
}) do
  leader(key, function()
    notes.run(cmd)
  end, "Obsidian " .. cmd)
end
require("which-key").add({ { "<leader>o", group = "notes" } })
