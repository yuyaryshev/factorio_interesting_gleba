require("scripts.guide")
local challenge=require("scripts.challenge")
script.on_init(challenge.init)
script.on_configuration_changed(challenge.init)

script.on_event(defines.events.on_chunk_generated,require("scripts.deposits"))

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
