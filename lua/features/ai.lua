return {
  ask = function()
    require("opencode").ask("@this: ", { submit = true })
  end,
  select = function()
    require("opencode").select()
  end,
  toggle = function()
    require("opencode").toggle()
  end,
}
