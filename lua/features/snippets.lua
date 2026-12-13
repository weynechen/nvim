-- Load only the VS Code snippet files requested for this filetype.
local M = {}
local function read(path)
  return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"), { skip_comments = true })
end
function M.list(ft)
  local root = vim.pack.get({ "friendly-snippets" })[1].path
  local result = {}
  for _, source in ipairs(read(root .. "/package.json").contributes.snippets) do
    local languages = type(source.language) == "table" and source.language or { source.language }
    if vim.tbl_contains(languages, ft) or vim.tbl_contains(languages, "all") then
      for name, spec in pairs(read(vim.fs.joinpath(root, source.path))) do
        local body = type(spec.body) == "table" and table.concat(spec.body, "\n") or spec.body
        if body then
          table.insert(result, { name = name, body = body })
        end
      end
    end
  end
  table.sort(result, function(a, b)
    return a.name < b.name
  end)
  return result
end
function M.select()
  vim.ui.select(M.list(vim.bo.filetype), {
    prompt = "Insert snippet",
    format_item = function(item)
      return item.name
    end,
  }, function(item)
    if not item then
      return
    end
    vim.schedule(function()
      local ok, err = pcall(vim.snippet.expand, item.body)
      if not ok then
        vim.notify(tostring(err), vim.log.levels.WARN)
      end
    end)
  end)
end
return M
