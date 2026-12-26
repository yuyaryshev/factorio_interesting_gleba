local grow=require("__interesting-gleba__.scripts.ripen")
local show=require("__interesting-gleba__.scripts.ui")
local F={}
function F.start(s,t)
  local p=game.connected_players[1]
  local pos=t.position
  local f=game.forces.player
  assert(not f.recipes["ig-mineral-seed"].enabled)
  f.technologies["planet-discovery-gleba"].researched=true
  assert(f.recipes["ig-mineral-seed"].enabled)
  assert(not f.recipes["agricultural-tower"].enabled)
  assert(f.recipes["ig-sort"].enabled and f.recipes["ig-cold-fruit"].enabled)
  assert(not f.recipes.biochamber.enabled)
  local spores=s.get_pollution(pos)
  local inv=game.create_inventory(10)
  if p then
    local spot=assert(s.find_non_colliding_position("character",pos,8,0.5))
    p.set_controller{type=defines.controllers.god}
    assert(p.teleport(spot,s))
    p.create_character()
    assert(p.character and p.controller_type==defines.controllers.character)
    p.get_main_inventory().clear()
    assert(p.mine_entity(t))
    inv.destroy()
    inv=p.get_main_inventory()
  else
    assert(t.mine{inventory=inv})
  end
  assert(inv.get_item_count("ig-mineral-seed")==1 and inv.get_item_count("ig-mineral-fruit")==50 and inv.get_item_count("wood")==60)
  if not p then inv.destroy() end
  log("IG-harvest OK player="..tostring(p~=nil).." spores="..(s.get_pollution(pos)-spores))
  assert(s.get_pollution(pos)-spores==15)
  assert(prototypes.entity["ig-mineral-tree"].harvest_emissions.spores==15)
  local drill={name="electric-mining-drill",position=pos,force="player"}
  local can=s.can_place_entity(drill)
  local tiles={}
  for i=-2,2 do for j=-2,2 do
    tiles[#tiles+1]={name="landfill",position={pos.x+i,pos.y+j}}
  end end
  if p then p.teleport({0,0},s) end
  for _,other in pairs(s.find_entities_filtered{position=pos,radius=4,type={"plant","tree","simple-entity"}}) do other.destroy() end
  s.set_tiles(tiles,true)
  log("IG-drill wet="..tostring(can).." landfill="..tostring(s.can_place_entity(drill)))
  assert(s.can_place_entity(drill))
  assert(s.count_entities_filtered{position={math.floor(pos.x)+0.5,math.floor(pos.y)+0.5},type="resource"}==1)
  f.chart(s,{{-320,-320},{320,320}})
end

function F.tower(s)
  local tiles={}
  for i=34,56 do for j=-11,11 do
    local ground=math.abs(i-45)<=1 and math.abs(j)<=1
    tiles[#tiles+1]={name=ground and "landfill" or "wetland-blue-slime",position={i,j}}
  end end
  for _,e in pairs(s.find_entities_filtered{area={{33,-12},{57,12}}}) do e.destroy() end
  s.set_tiles(tiles,true)
  local tower=s.create_entity{name="agricultural-tower",position={45.5,0.5},force="player"}
  assert(tower.get_inventory(defines.inventory.agricultural_tower_input).insert{name="ig-mineral-seed",count=1}==1)
  storage.tower=tower
  storage.rounds=0
end
function F.tick(t)
  local tower=storage.tower
  tower.energy=1e7
  if t%30==0 and storage.rounds<2 then
    for _,tree in pairs(tower.owned_plants) do
      if tree.valid and tree.tick_grown>game.tick then tree.tick_grown=game.tick end
    end
    local out=tower.get_inventory(defines.inventory.agricultural_tower_output)
    if out.get_item_count("ig-mineral-seed")==1 then
      assert(out.get_item_count("ig-mineral-fruit")==50 and out.get_item_count("wood")==60)
      storage.rounds=storage.rounds+1
      assert(tower.surface.count_entities_filtered{position=tower.position,radius=10,type="resource"}==0)
      log("IG-tower harvest "..storage.rounds.." no new ore, spores="..tower.surface.get_total_pollution())
      out.clear()
      tower.get_inventory(defines.inventory.agricultural_tower_input).insert{name="ig-mineral-seed",count=1}
    end
  end
  local p=game.connected_players[1]
  if not p then return end
  if t==16 and p.controller_type==defines.controllers.cutscene then p.exit_cutscene() end
  if t==20 then
    if p.controller_type~=defines.controllers.character then
      p.set_controller{type=defines.controllers.god}
      assert(p.teleport({-7,-2},storage.s))
      local character=storage.s.create_entity{name="character",position={-7,-2},force="player"}
      p.set_controller{type=defines.controllers.character,character=character}
    end
    assert(p.controller_type==defines.controllers.character)
    local inv=p.get_main_inventory()
    p.teleport({-7,-2},storage.s)
    inv.insert{name="ig-pectin-barrel",count=2}
    local a=storage.s.find_entities_filtered{name="ig-mineral-tree",position=p.position,radius=6}
    assert(#a>=2)
    a[1].tick_grown=game.tick+3000
    assert(a[1].tick_grown>game.tick and a[2].tick_grown<=game.tick)
    grow(p,a)
    assert(a[1].tick_grown==game.tick and inv.get_item_count("ig-pectin-barrel")==1)
    grow(p,a)
    assert(a[1].tick_grown<=game.tick and inv.get_item_count("ig-pectin-barrel")==1)
    log("IG-manual pectin OK")
    p.teleport({20,16},storage.s)

  elseif t==115 then
    show(p,1,0)
  elseif t==120 or t==130 then
    game.take_screenshot{player=p,show_gui=true,resolution=p.display_resolution,path="guide"..t..".png",force_render=true}
  elseif t==125 then show(p,2,0)
  elseif t==135 then
    p.opened=nil
    p.set_controller{type=defines.controllers.remote,surface=storage.s,position={0,0}}
    p.zoom=0.13
  elseif t==150 then
    log("IG-map render "..p.render_mode)
    game.take_screenshot{player=p,show_gui=true,resolution=p.display_resolution,zoom=0.09,path="map.png",force_render=true}
    log("IG-FIELD-PASS")
  end
end
return F
