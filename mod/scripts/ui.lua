local pages={
  {"intro","harvest","seed","tower","fuel","pectin","cake","power","economy","dry","bioflux","science","travel","eggs","bacteria","rocket","limit","spoil"},
  {"surplus","compare","save-fruit","save-jelly","save-flux","no-ship","odds","unseal","restart","warning"}
}
local function show(player,index,done)
  local root=player.gui.screen
  if root.ig_window then root.ig_window.destroy() end
  local width=math.min(720,math.floor(player.display_resolution.width/player.display_scale)-90)
  local height=math.min(720,math.floor(player.display_resolution.height/player.display_scale)-110)
  local frame=root.add{type="frame",name="ig_window",direction="vertical",caption={"shortcut-name.ig-guide"}}
  local controls=frame.add{type="flow"}
  for i,name in ipairs{"steps","surplus"} do
    controls.add{type="button",name="ig_page_"..i,caption={"ig."..name},toggled=i==index}
  end
  controls.add{type="button",name="ig_close",caption={"ig.close"}}
  local progress=frame.add{type="label",name="progress",caption={"ig.progress",done}}
  progress.style.font_color={1,0.79,0.38}
  local list=frame.add{type="scroll-pane",vertical_scroll_policy="auto",horizontal_scroll_policy="never"}
  list.style.width=width
  list.style.height=height-108
  for _,key in ipairs(pages[index]) do
    local row=list.add{type="frame",style="inside_shallow_frame",direction="vertical"}
    row.style.horizontally_stretchable=true
    row.style.padding=9
    local label=row.add{type="label",caption={"ig."..key}}
    label.style.single_line=false
    label.style.width=width-56
  end
  frame.force_auto_center()
  player.opened=frame
end
return show
