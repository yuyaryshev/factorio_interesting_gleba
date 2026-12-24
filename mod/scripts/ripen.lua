local function ripen(player,trees)
  local character=player.character
  if not character or player.controller_type~=defines.controllers.character then return end
  local inv=character.get_main_inventory()
  local count=0
  for _,tree in pairs(trees) do
    if tree.valid and tree.type=="plant" and tree.surface==character.surface
      and tree.tick_grown>game.tick and player.can_reach_entity(tree) then
      local stack
      for _,quality in pairs(prototypes.quality) do
        stack=inv.find_item_stack{name="ig-pectin-barrel",quality=quality.name}
        if stack then break end
      end
      if not stack then break end
      stack.count=stack.count-1
      tree.tick_grown=game.tick
      count=count+1
    end
  end
  player.create_local_flying_text{text={"ig.grown",count},create_at_cursor=true}
end
return ripen
