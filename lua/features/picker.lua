local M = {}
function M.open(source, opts)
  return Snacks.picker[source](opts)
end
function M.files()
  return M.open("files")
end
function M.grep()
  return M.open("grep")
end
function M.commands()
  return M.open("commands")
end
function M.replace(opts)
  require("grug-far").open(opts)
end
return M
