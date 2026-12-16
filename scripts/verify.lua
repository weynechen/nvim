-- Run only in an isolated configuration. Loads real plugins and a mock remote tree.
local function verify()
  assert(not package.loaded.lazy and not _G.LazyVim)
  local lock = vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath("config") .. "/nvim-pack-lock.json"), "\n"))
  local installed = vim.pack.get()
  for _, pkg in ipairs(installed) do
    assert(lock.plugins[pkg.spec.name].rev == pkg.rev, pkg.spec.name)
  end
  assert(#installed == vim.tbl_count(lock.plugins))
  assert(vim.g.mapleader == " " and vim.g.colors_name == "vscode", "Leader/theme")
  assert(vim.o.shiftwidth == 4 and not vim.g.autoformat, "Editor defaults")
  local snacks = require("plugins.ui")
  assert(snacks.picker.sources.explorer.layout.layout.width == 30, "Explorer width")
  assert(snacks.dashboard.preset.header:find("Weyne"), "Dashboard")
  local count = 0
  local function check(mode, keys, prefix)
    for key in keys:gmatch("%S+") do
      local lhs = (prefix or "") .. key
      assert(next(vim.fn.maparg(lhs, mode, false, true)), "Missing " .. mode .. " " .. lhs)
      count = count + 1
    end
  end
  check(
    "n",
    [[<C-s> <C-q> <C-n> <C-p> <C-S-p> <C-S-f> <C-S-e> <C-f> <C-z> <C-S-z> <C-/> <C-a>
    <A-Up> <A-Down> <A-S-Up> <A-S-Down> <C-S-l> <C-\> <C-S-\> <C-h> <C-j> <C-k> <C-l> <C-Tab> <C-S-Tab>
    <C-1> <C-2> <C-3> <C-4> <C-5> <C-g> <Esc> J n N <C-`> | s S]]
  )
  check("i", "<Tab> <S-Tab> <CR> <C-j> <C-k> <C-b> <C-f> <C-Space> <C-s> <A-Up> <A-Down>")
  check("x", "<C-/> <A-Up> <A-Down> < >")
  check("t", "<C-`>")
  check("t", "tt", " ")
  check(
    "n",
    [[h e E fe fE ft fT ff fF fr sg sG fb n l tt xx xX xs xl xq cs Dc Dl Do Ds Dw Db gg gf gb gd gh gH gq
    sr sw sf qs ql qd z Z . S bd cR gB u]],
    " "
  )
  assert(vim.fn.maparg(" h", "n", false, true).desc == "Dashboard")
  assert(vim.fn.maparg("<C-h>", "n") == "<C-W>h" or vim.fn.maparg("<C-h>", "n") == "<C-w>h")
  assert(vim.fn.maparg("<C-/>", "n") == "gcc")
  assert(vim.fn.maparg("<C-d>", "n") == "", "Ctrl+d must stay native half-page scroll")
  for _, key in ipairs({ "<F5>", " db", " oo", " tw", " gpr", " ha", " h1" }) do
    assert(vim.fn.maparg(key, "n") == "", "removed feature still mapped: " .. key)
  end
  vim.fn.maparg(" u", "n", false, true).callback()
  assert(vim.bo.filetype == "nvim-undotree")
  vim.wait(50)
  vim.cmd.Undotree()
  assert(vim.o.autocomplete)
  assert(vim.o.wildmode:find("noselect") and #vim.api.nvim_get_autocmds({ event = "CmdlineChanged", group = "UserConfig" }) > 0, "Cmdline autocompletion")
  local terminal = require("features.terminal")
  terminal()
  local shell = vim.api.nvim_get_current_buf()
  assert(vim.bo.buftype == "terminal" and vim.bo.channel > 0)
  local channel = vim.bo.channel
  terminal()
  assert(vim.fn.bufwinid(shell) == -1)
  terminal()
  assert(vim.api.nvim_get_current_buf() == shell)
  vim.fn.chansend(channel, "exit\n")
  assert(
    vim.wait(3000, function()
      return not vim.api.nvim_buf_is_valid(shell)
    end),
    "Terminal did not close"
  )
  assert(vim.fn.maparg("<C-e>", "i") == "", "Ctrl-E must use native cancellation")
  assert(#require("features.snippets").list("python") > 0)
  assert(vim.fn.maparg("ys", "n") ~= "")
  assert(vim.fn.maparg("S", "x", false, true).desc == "Flash Treesitter")
  assert(#vim.lsp.config.jsonls.settings.json.schemas > 0)
  for _, command in ipairs({ "Neotree", "DistantLaunch", "Oil", "DiffviewOpen" }) do
    if vim.fn.exists(":" .. command) ~= 2 then
      vim.api.nvim_exec_autocmds("CmdUndefined", { pattern = command })
    end
    assert(vim.fn.exists(":" .. command) == 2, command)
  end
  assert(type(require("neo-tree.sources.distant").navigate) == "function")
  assert(type(require("features.terminal")) == "function" and type(Snacks.picker.files) == "function")
  assert(vim.lsp.config.ty.settings.ty.diagnosticMode == "workspace")
  local api = require("distant.api")
  api.is_ready = function()
    return true
  end
  api.read_dir = function(opts, cb)
    assert(opts.path == (vim.g.distant_root or "/") and opts.absolute)
    cb(nil, { entries = { { path = "/hello.txt", file_type = "file" } } })
  end
  vim.cmd("Neotree source=distant position=left")
  assert(
    vim.wait(1500, function()
      local state = require("neo-tree.sources.manager").get_state("distant")
      return state.tree and state.tree:get_node("/hello.txt") ~= nil
    end),
    "Remote tree did not render"
  )

  local language_keys = {
    rust = "rr rt re rc rp rj rh",
    toml = "ct cr cv cf cd cu cU cA",
    go = "gr gt gtf gc gi ge gs ga",
    cpp = "lh lt lm la cg cb cr cy ct cl co cc",
    typescript = "jo js jr jf ja jd jR",
  }
  local global_count = count
  for ft, keys in pairs(language_keys) do
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_call(buf, function()
      if ft == "toml" then
        vim.api.nvim_buf_set_name(buf, vim.fn.tempname() .. "/Cargo.toml")
        vim.api.nvim_exec_autocmds("BufNewFile", { buffer = buf })
      end
      vim.bo[buf].filetype = ft
      check("n", keys, " ")
      local first = " " .. keys:match("^%S+")
      assert(vim.fn.maparg(first, "n", false, true).buffer == 1, ft)
      vim.bo[buf].filetype = "text"
      assert(vim.fn.maparg(first, "n", false, true).buffer ~= 1, "stale keys for " .. ft)
    end)
  end
  assert(vim.v.errmsg == "", vim.v.errmsg)
  io.stderr:write(("Integration OK (%d global, %d language mappings)\n"):format(global_count, count - global_count))
end
local ok, err = xpcall(verify, debug.traceback)
if not ok then
  io.stderr:write(err .. "\n")
  vim.cmd("cquit 1")
end
vim.cmd("qa!")
