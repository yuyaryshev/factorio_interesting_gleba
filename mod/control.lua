require("scripts.guide")
local challenge=require("scripts.challenge")
script.on_init(challenge.init)
script.on_configuration_changed(challenge.init)

local ores={"iron-ore","copper-ore","coal","stone"}
script.on_event(defines.events.on_chunk_generated,function(e)
  local s,p=e.surface,e.position
  if not s.planet or s.planet.name~="gleba" or p.x < -10 or p.x>=10 or p.y < -10 or p.y>=10 then return end
  for _,tree in pairs(s.find_entities_filtered{area=e.area,name="ig-mineral-tree"}) do
    local pos=tree.valid and tree.position
    if pos and math.floor(pos.x/32)==p.x and math.floor(pos.y/32)==p.y
      and pos.x^2+pos.y^2<=320^2 and s.get_tile(pos).name=="wetland-blue-slime"
      and s.count_entities_filtered{type="resource",position=pos,radius=0.8,limit=1}==0 then
      s.create_entity{name="ig-trace-"..ores[math.random(4)],position=pos,amount=math.random(1,9)}
    end
  end
end)

local ripen=require("scripts.ripen")
script.on_event({defines.events.on_player_selected_area,defines.events.on_player_alt_selected_area},function(e)
  if e.item=="ig-applicator" then ripen(game.get_player(e.player_index),e.entities) end
end)

script.on_event(prototypes.recipe["ig-pectin"].on_crafted_event,function(e)
  local out=e.entity.get_output_inventory()
  local sample=out.find_item_stack{name="ig-sample",quality=e.product_quality}
  if not sample then return end
  local loss=math.floor(4*sample.spoil_percent+0.5)
  sample.clear()
  if loss>0 then
    out.remove{name="ig-pectin-barrel",quality=e.product_quality,count=loss}
  end
end)
