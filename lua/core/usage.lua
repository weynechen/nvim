-- Count which plugins are reached from config mappings and Ex commands, so
-- unused plugins can be spotted. Counts are merged into a JSON file on exit.
local M = {}
local path = vim.fn.stdpath("state") .. "/plugin-usage.json"
-- Session deltas only; merged with the file on exit so parallel sessions add up.
local session = { plugins = {}, actions = {} }
local started = os.time()

local function plugin_of(source)
  return source and source:match("/pack/core/opt/([^/]+)/")
end

local function bump(tbl, key, plugin)
  local entry = tbl[key] or { count = 0 }
  entry.count = entry.count + 1
  entry.last = os.time()
  entry.plugin = entry.plugin or plugin
  tbl[key] = entry
end

local function record(action, plugin)
  bump(session.actions, action, plugin)
  if plugin then
    bump(session.plugins, plugin)
  end
end

-- Run fn and report the first plugin whose code it calls. Stopping at the
-- first plugin frame credits the direct callee, not autocommands it triggers.
local function pack(...)
  return { n = select("#", ...), ... }
end

local function first_plugin(fn, ...)
  local found, calls = nil, 0
  local old = { debug.gethook() }
  debug.sethook(function()
    calls = calls + 1
    local info = debug.getinfo(2, "S")
    found = plugin_of(info and info.source)
    if found or calls > 5000 then
      debug.sethook()
    end
  end, "c")
  local result = pack(pcall(fn, ...))
  debug.sethook(unpack(old))
  return found, result
end

-- Plugin that defines a user command, or nil for built-in and config commands.
local function command_plugin(name)
  local def = vim.api.nvim_get_commands({})[name]
  if not def then
    return nil
  end
  if def.callback then
    return plugin_of(debug.getinfo(def.callback, "S").source)
  end
  local script = def.script_id and def.script_id > 0 and vim.fn.getscriptinfo({ sid = def.script_id })[1]
  return script and plugin_of(script.name)
end

local function run_command(cmd)
  local ok, err = pcall(vim.cmd, cmd)
  if not ok then
    vim.api.nvim_echo({ { (tostring(err):gsub("^Vim:", "")), "ErrorMsg" } }, true, {})
  end
end

-- Wrap a mapping rhs so each use is counted. Plain key sequences are left
-- alone: they cannot reach plugin code except through a command.
function M.wrap(rhs, label)
  if type(rhs) == "string" then
    local cmd = rhs:match("^<[cC][mM][dD]>(.-)<[cC][rR]>$")
    if not cmd then
      return rhs
    end
    return function()
      local ok, parsed = pcall(vim.api.nvim_parse_cmd, cmd, {})
      record(label, ok and command_plugin(parsed.cmd) or nil)
      run_command(cmd)
    end
  end
  return function(...)
    local plugin, result = first_plugin(rhs, ...)
    record(label, plugin)
    if not result[1] then
      error(result[2], 0)
    end
    return unpack(result, 2, result.n)
  end
end

local function load()
  local fd = io.open(path, "r")
  local data = fd and vim.json.decode(fd:read("*a"))
  if fd then
    fd:close()
  end
  return type(data) == "table" and data or {}
end

local function save()
  if next(session.actions) == nil then
    return
  end
  local data = load()
  data.since = data.since or started
  for _, kind in ipairs({ "plugins", "actions" }) do
    data[kind] = data[kind] or {}
    for key, delta in pairs(session[kind]) do
      local entry = data[kind][key] or { count = 0 }
      entry.count = entry.count + delta.count
      entry.last = math.max(entry.last or 0, delta.last)
      entry.plugin = delta.plugin or entry.plugin
      data[kind][key] = entry
    end
  end
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  vim.fn.writefile({ vim.json.encode(data) }, path)
  session = { plugins = {}, actions = {} }
end

local function sorted(tbl)
  local list = {}
  for key, entry in pairs(tbl) do
    list[#list + 1] = vim.tbl_extend("force", { key = key }, entry)
  end
  table.sort(list, function(a, b)
    return a.count > b.count or (a.count == b.count and a.key < b.key)
  end)
  return list
end

local function report()
  save()
  local data = load()
  local plugins = data.plugins or {}
  local date = function(t)
    return os.date("%Y-%m-%d", t)
  end
  local lines = {
    "# Plugin usage" .. (data.since and (" since " .. date(data.since)) or ""),
    "",
    "Counts mappings from lua/core/keys.lua and Ex commands. Plugins that work",
    "through autocommands, highlighting or as libraries (Tree-sitter, lualine,",
    "mini.pairs, nui ...) stay at 0 here even when they are in use.",
    "",
    "## Never used",
    "",
  }
  local names = vim.tbl_map(function(p)
    return p.spec.name
  end, vim.pack.get())
  table.sort(names)
  for _, name in ipairs(names) do
    if not plugins[name] then
      lines[#lines + 1] = "- " .. name
    end
  end
  lines[#lines + 1] = ""
  lines[#lines + 1] = "## Used"
  lines[#lines + 1] = ""
  for _, p in ipairs(sorted(plugins)) do
    lines[#lines + 1] = ("- %-32s %6d  last %s"):format(p.key, p.count, date(p.last))
  end
  lines[#lines + 1] = ""
  lines[#lines + 1] = "## Actions"
  lines[#lines + 1] = ""
  for _, a in ipairs(sorted(data.actions or {})) do
    lines[#lines + 1] = ("- %-32s %6d  %s"):format(a.key, a.count, a.plugin or "-")
  end
  vim.cmd("botright new")
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "markdown"
end

function M.setup()
  local group = vim.api.nvim_create_augroup("plugin_usage", { clear = true })
  vim.api.nvim_create_autocmd("CmdlineLeave", {
    group = group,
    callback = function()
      if vim.fn.getcmdtype() ~= ":" or vim.v.event.abort then
        return
      end
      local ok, parsed = pcall(vim.api.nvim_parse_cmd, vim.fn.getcmdline(), {})
      -- Only user commands can belong to a plugin.
      if ok and parsed.cmd:match("^%u") then
        record(":" .. parsed.cmd, command_plugin(parsed.cmd))
      end
    end,
  })
  vim.api.nvim_create_autocmd("VimLeavePre", { group = group, callback = save })
  vim.api.nvim_create_user_command("PluginUsage", report, { desc = "Show how often plugins are used" })
end

return M
