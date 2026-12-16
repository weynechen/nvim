local function prompt(command, label, default)
  return function()
    vim.ui.input({ prompt = label, default = default }, function(value)
      if value and value ~= "" then
        vim.api.nvim_cmd({ cmd = command, args = { value } }, {})
      end
    end)
  end
end
return {
  connect = prompt("DistantConnect", "Address: ", vim.g.distant_address),
  launch = prompt("DistantLaunch", "SSH address: ", vim.g.distant_address),
  workspace = prompt("DistantOpen", "Remote directory: ", vim.g.distant_root or "/"),
  open = function()
    vim.cmd("DistantOpen")
  end,
  shell = function()
    vim.cmd("DistantShell")
  end,
  browse = function()
    vim.cmd("Neotree source=distant position=left")
  end,
}
