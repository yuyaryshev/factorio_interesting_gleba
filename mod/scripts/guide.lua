local render=require("scripts.ui")
local function show(player,index)
  render(player,index,storage.progress[player.force.index] or 0)
end
script.on_event(defines.events.on_lua_shortcut,function(e)
  if e.prototype_name~="ig-guide" then return end
  local p=game.get_player(e.player_index)
  local w=p.gui.screen.ig_window
  if w then w.destroy() else show(p,1) end
end)
script.on_event(defines.events.on_gui_click,function(e)
  if not e.element.valid then return end
  local p=game.get_player(e.player_index)
  local w=p.gui.screen.ig_window
  if not w then return end
  local name=e.element.name
  if name=="ig_close" then w.destroy()
  elseif name=="ig_page_1" then show(p,1)
  elseif name=="ig_page_2" then show(p,2) end
end)
script.on_event(defines.events.on_gui_closed,function(e)
  if e.element and e.element.valid and e.element.name=="ig_window" then e.element.destroy() end
end)
script.on_nth_tick(30,function()
  for _,p in pairs(game.connected_players) do
    local w=p.gui.screen.ig_window
    if w then w.progress.caption={"ig.progress",storage.progress[p.force.index] or 0} end
  end
end)
commands.add_command("ig-guide",{"shortcut-name.ig-guide"},function(e)
  if e.player_index then show(game.get_player(e.player_index),1) end
end)
