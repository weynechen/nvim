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
    [[<C-s> <C-q> <C-n> <C-p> <C-S-p> <C-S-f> <C-S-e> <C-f> <C-z> <C-S-z> <C-/> <C-a> <C-d>
    <A-Up> <A-Down> <A-S-Up> <A-S-Down> <C-S-l> <C-\> <C-S-\> <C-h> <C-j> <C-k> <C-l> <C-Tab> <C-S-Tab>
    <C-1> <C-2> <C-3> <C-4> <C-5> <C-g> <Esc> J n N <C-`> | <F5> <F10> <F11> <F12> s S]]
  )
  check("i", "<Tab> <S-Tab> <CR> <C-j> <C-k> <C-b> <C-f> <C-Space> <C-s> <A-Up> <A-Down>")
  check("x", "<C-/> <A-Up> <A-Down> < >")
  check("t", "<C-`>")
  check("t", "tt at", " ")
  check("x", "aa as", " ")
  check(
    "n",
    [[h e E fe fE ft fT ff fF fr sg sG fb n l tt xx xX xs xl xq cs aa as at Dc Dl Do Ds Dw Db gg gf gb gd gh gH gq gpr gpc gis gic
    ha hh h1 h2 h3 h4 hp hn sr sw sf qs ql qd z Z . S bd cR gB u tw db dB dl dr du dc dq
    oo on oq os ot oy ob ol od ov op owp ok owk opk]],
    " "
  )
  assert(vim.fn.maparg(" h", "n", false, true).desc == "Dashboard")
  assert(vim.fn.maparg("<C-h>", "n") == "<C-W>h" or vim.fn.maparg("<C-h>", "n") == "<C-w>h")
  assert(vim.fn.maparg("<C-/>", "n") == "gcc")
  vim.fn.maparg(" u", "n", false, true).callback()
  assert(vim.bo.filetype == "nvim-undotree")
  vim.wait(50)
  vim.cmd.Undotree()
  assert(vim.o.autocomplete)
  local terminal = require("config.terminal")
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
  require("plugins.debug")
  for _, command in ipairs({ "Neotree", "DistantLaunch", "Obsidian", "Octo", "Oil", "DiffviewOpen" }) do
    if vim.fn.exists(":" .. command) ~= 2 then
      vim.api.nvim_exec_autocmds("CmdUndefined", { pattern = command })
    end
    assert(vim.fn.exists(":" .. command) == 2, command)
  end
  assert(type(require("opencode").ask) == "function")
  assert(type(require("neo-tree.sources.distant").navigate) == "function")
  assert(type(require("config.terminal")) == "function" and type(Snacks.picker.files) == "function")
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
  vim.cmd("packadd crates.nvim")
  local language_keys = {
    rust = "rd rr rt re rc rp rj rh",
    toml = "ct cr cv cf cd cu cU cA",
    go = "gr gt gtf gc gi ge gs ga",
    cpp = "lh lt lm la cg cb cr cd cy ct cl co cc",
    typescript = "jo js jr jf ja jd jR",
  }
  local global_count = count
  for ft, keys in pairs(language_keys) do
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_call(buf, function()
      if ft == "toml" then
        vim.api.nvim_buf_set_name(buf, vim.fn.tempname() .. "/Cargo.toml")
      end
      vim.api.nvim_exec_autocmds("FileType", { group = "UserLanguageKeys", pattern = ft })
      check("n", keys, " ")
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
