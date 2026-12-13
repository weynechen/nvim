local keys = require("core.keys")
local map = keys.map
local leader = keys.leader
local root = require("core.root")
local git = require("features.git")
map("n", "<leader>gb", function()
  git.signs.toggle_current_line_blame()
end, { desc = "Toggle line blame" })
map("n", "<leader>gf", function()
  git.history()
end, { desc = "LazyGit file history" })
leader("gg", function()
  git.open({ cwd = root() })
end, "LazyGit")
leader("gG", function()
  git.open()
end, "LazyGit (cwd)")
leader("gB", function()
  git.browse()
end, "Git browse", { "n", "x" })
leader("gY", function()
  git.browse({
    open = function(url)
      vim.fn.setreg("+", url)
    end,
  })
end, "Copy Git URL", { "n", "x" })
for key, cmd in pairs({
  gd = "DiffviewOpen",
  gh = "DiffviewFileHistory %",
  gH = "DiffviewFileHistory",
  gq = "DiffviewClose",
  gpr = "Octo pr list",
  gpc = "Octo pr create",
  gis = "Octo issue list",
  gic = "Octo issue create",
  gi = "Octo issue list",
  gp = "Octo pr list",
  gI = "Octo issue search",
  gP = "Octo pr search",
}) do
  leader(key, "<cmd>" .. cmd .. "<cr>", cmd)
end
for key, action in pairs({
  ghs = "stage_hunk",
  ghr = "reset_hunk",
  ghS = "stage_buffer",
  ghR = "reset_buffer",
  ghp = "preview_hunk_inline",
  ghb = "blame_line",
  ghB = "blame",
  ghd = "diffthis",
  ghu = "undo_stage_hunk",
}) do
  leader(key, function()
    git.signs[action]()
  end, action)
end
leader("ghD", function()
  git.signs.diffthis("~")
end, "Diff previous")
for key, source in pairs({ fg = "git_files", gs = "git_status", gS = "git_stash", gL = "git_log", gl = "git_log" }) do
  leader(key, function()
    require("features.picker").open(source, key == "gl" and { cwd = root() } or {})
  end, source)
end
