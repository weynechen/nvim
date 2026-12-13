-- Keep one shell per project. Hiding the split leaves its job running.
local shells = {}
return function(cwd)
  local current = vim.api.nvim_get_current_buf()
  if vim.b[current].project_shell then
    if vim.fn.winnr("$") == 1 then
      vim.cmd.enew()
      return
    end
    vim.cmd.hide()
    return
  end
  cwd = cwd or vim.fn.getcwd()
  local buf = shells[cwd]
  if buf and vim.api.nvim_buf_is_valid(buf) then
    local win = vim.fn.bufwinid(buf)
    if win ~= -1 then
      vim.api.nvim_win_hide(win)
      return
    end
    vim.cmd("botright sbuffer " .. buf)
  else
    vim.cmd("botright new")
    buf = vim.api.nvim_get_current_buf()
    vim.bo[buf].bufhidden = "hide"
    vim.bo[buf].buflisted = false
    vim.b[buf].project_shell = true
    shells[cwd] = buf
    vim.api.nvim_create_autocmd("TermClose", {
      buffer = buf,
      once = true,
      callback = function()
        if shells[cwd] == buf then
          shells[cwd] = nil
        end
        if vim.v.event.status == 0 then
          vim.schedule(function()
            if vim.api.nvim_buf_is_valid(buf) then
              vim.api.nvim_buf_delete(buf, { force = true })
            end
          end)
        end
      end,
    })
    vim.fn.jobstart({ vim.o.shell }, { term = true, cwd = cwd })
  end
  vim.api.nvim_win_set_height(0, math.max(3, math.floor(vim.o.lines * 0.3)))
  vim.wo.number = false
  vim.wo.relativenumber = false
  vim.cmd.startinsert()
end
