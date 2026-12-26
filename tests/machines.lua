local M={}

local inputs={"agricultural-science-pack","pentapod-egg","bioflux","iron-bacteria"}
local function report(s) log("IG-"..s) end
local function machine(recipe,asm)
  local n=#storage.machines
  local e=storage.s.create_entity{name=asm or "biochamber",position={-39+n%14*6,30+math.floor(n/14)*6},force="player",raise_built=true}
  assert(e,recipe)
  e.set_recipe(recipe)
  assert(e.get_recipe() and e.get_recipe().name==recipe,recipe)
  if not asm then assert(e.get_fuel_inventory().insert{name="ig-stabilized-nutrients",count=100}>0) end
  storage.machines[n+1]=e
  return e
end
local function give(e,name,count,age)
  local inv=e.get_inventory(defines.inventory.crafter_input)
  local inserted=inv.insert{name=name,count=count}
  assert(inserted==count,name.." "..inserted.."/"..count)
  if age then inv.find_item_stack(name).spoil_percent=age end
end
local function fill(e,name,n)
  assert(e.insert_fluid{name=name,amount=n}==n,name)
end
local function got(e,name)
  return e.get_output_inventory().get_item_count(name)
end
function M.start()
  local s=storage.s
  local f=game.forces.player
  for _,tech in ipairs{"planet-discovery-gleba","agriculture","jellynut","yumako","biochamber","bioflux","artificial-soil","bacteria-cultivation","agricultural-science-pack"} do
    f.technologies[tech].research_recursive()
  end
  assert(not f.technologies["ig-uranium"].enabled)
  local tiles={}
  for x=-46,46 do for y=26,62 do tiles[#tiles+1]={name="landfill",position={x,y}} end end
  for _,e in pairs(s.find_entities_filtered{area={{-46,26},{46,62}}}) do e.destroy() end
  s.set_tiles(tiles,true)
  storage.machines={}
  storage.dryers={}
  for i,name in ipairs{"stone-furnace","steel-furnace","electric-furnace"} do
    for j,crop in ipairs{"yumako","bioflux"} do
      local e=assert(s.create_entity{name=name,position={-40+i*6,45+j*6},force=f})
      if e.burner then e.get_fuel_inventory().insert{name="coal",count=10} end
      give(e,crop,50)
      table.insert(storage.dryers,{e=e,crop=crop})
    end
  end
  local crafter=assert(s.create_entity{name="character",position={0,57},force=f})
  crafter.insert{name="iron-ore",count=10}
  crafter.insert{name="copper-ore",count=9}
  crafter.insert{name="jellynut-seed",count=1}
  assert(crafter.get_craftable_count("ig-mineral-seed")==0)
  crafter.insert{name="copper-ore",count=1}
  assert(crafter.begin_crafting{recipe="ig-mineral-seed",count=1}==1)
  storage.crafter=crafter
  storage.seed=machine("ig-mineral-seed","assembling-machine-1")
  give(storage.seed,"iron-ore",10)
  give(storage.seed,"copper-ore",10)
  give(storage.seed,"jellynut-seed",1)
  storage.soils={}
  for _,crop in ipairs{"yumako","jellynut"} do
    local name="artificial-"..crop.."-soil"
    for _,prefix in ipairs{"","ig-"} do
      local e=machine(prefix..name,"assembling-machine-2")
      give(e,crop.."-seed",2)
      give(e,"landfill",5)
      give(e,"nutrients",50)
      if prefix=="ig-" then give(e,"ig-pectin-barrel",4) end
      table.insert(storage.soils,{e=e,name=name,count=prefix=="ig-" and 12 or 10})
    end
  end
  storage.assays={}
  for i=1,20 do storage.assays[i]=machine("ig-challenge") end
  storage.stale={}
  for i=1,4 do
    local e=machine("ig-challenge")
    storage.stale[i]=e
    for j,name in ipairs(inputs) do give(e,name,1,i==j and 0.06 or 0) end
  end
  storage.early={}
  for _,name in ipairs{"assembling-machine-1","biochamber"} do
    local m=machine("ig-cold-fruit",name=="assembling-machine-1" and name or nil)
    give(m,"ig-mineral-fruit",4,0.75)
    give(m,"ice",16)
    give(m,"carbon",12)
    storage.early[name]=m
  end
  storage.metal={}
  for _,metal in ipairs{"iron-bacteria","copper-bacteria"} do
    local dry=machine("ig-"..metal)
    give(dry,metal,1)
    give(dry,"ig-dried-bioflux",1)
    local live=machine(metal.."-cultivation")
    give(live,metal,1)
    give(live,"bioflux",1)
    storage.metal[metal]={dry,live}
  end
  local sort=machine("ig-sort","assembling-machine-1")
  give(sort,"ig-mineral-fruit",20)
  storage.sort=sort
  storage.pectin={}
  for i=1,3 do
    local e=machine("ig-pectin","assembling-machine-3")
    give(e,"jelly",4,({0,0.5,0.95})[i])
    give(e,"ig-mineral-fruit",1,0.8)
    fill(e,"water",20)
    storage.pectin[i]=e
  end
  local cold=machine("ig-cold-pectin")
  give(cold,"nutrients",5,0.98)
  give(cold,"ig-pectin-barrel",1)
  give(cold,"ice",3)
  give(cold,"carbon",2)
  storage.cold=cold
  storage.reserve=machine("ig-reserve")
  give(storage.reserve,"pentapod-egg",100)
  give(storage.reserve,"ig-pectin-barrel",50)
  storage.savers={}
  for i=1,3 do
    local e=machine("ig-preserve")
    give(e,"agricultural-science-pack",20,0.4)
    storage.savers[i]=e
  end
  storage.restarts={}
  for _,v in ipairs{{"ig-feed-bioflux","ig-dried-bioflux",20},{"ig-feed-yumako","ig-dried-yumako",40},{"nutrients-from-spoilage","spoilage",400}} do
    local a=machine(v[1],"assembling-machine-3")
    local b=machine("ig-restart")
    b.get_fuel_inventory().clear()
    give(b,"ig-stabilized-pentapod-egg",1)
    table.insert(storage.restarts,{a=a,b=b,source=v[2],left=v[3]})
  end
end

function M.tick(t)
  for _,e in ipairs(storage.machines) do if not e.burner then e.energy=1e7 end end
  for _,v in ipairs(storage.dryers) do if not v.e.burner then v.e.energy=1e7 end end
  if t%10==0 then
    for i,e in ipairs(storage.assays) do
      local target=i==20 and 73 or 75
      if e.products_finished<target and not e.is_crafting() and e.get_inventory(defines.inventory.crafter_input).is_empty() then
        for _,name in ipairs(inputs) do give(e,name,1) end
      end
    end
    for _,e in ipairs(storage.savers) do
      e.insert_fluid{name="ig-pectin",amount=800}
      e.insert_fluid{name="sulfuric-acid",amount=80}
    end
    for _,v in ipairs(storage.restarts) do
      local a,b=v.a,v.b
      if v.left>0 then v.left=v.left-a.get_inventory(defines.inventory.crafter_input).insert{name=v.source,count=v.left} end
      if not v.started and got(a,"nutrients")>=35 then
        a.get_output_inventory().remove{name="nutrients",count=5}
        b.get_fuel_inventory().insert{name="nutrients",count=5}
        v.started=true
      end
      if not v.done and got(b,"pentapod-egg")==1 then
        b.get_output_inventory().clear()
        b.set_recipe("pentapod-egg")
        give(b,"pentapod-egg",1)
        a.get_output_inventory().remove{name="nutrients",count=30}
        give(b,"nutrients",30)
        fill(b,"water",60)
        v.done=true
      end
    end
  end
  if t==700 then
    assert(storage.crafter.get_item_count("ig-mineral-seed")==1)
    assert(got(storage.seed,"ig-mineral-seed")==1)
    assert(storage.seed.get_inventory(defines.inventory.crafter_input).is_empty())
    report("mineral seed by hand and in assembler: 10 iron + 10 copper + 1 jellynut seed -> 1")
    for _,v in ipairs(storage.soils) do assert(got(v.e,v.name)==v.count,v.name) end
    report("both soils 10/12")
    for b,pair in pairs(storage.metal) do
      assert(got(pair[1],b)==2 and got(pair[2],b)==4)
    end
    report("dry and live bacteria 2/4")
    for i,e in ipairs(storage.pectin) do
      assert(got(e,"ig-pectin-barrel")==({4,2,0})[i])
      assert(got(e,"ig-sample")==0)
    end
    report("pectin 4/2/0")
    local stack=storage.cold.get_output_inventory().find_item_stack("ig-stabilized-nutrients")
    assert(stack and stack.spoil_percent<0.001)
    assert(got(storage.reserve,"ig-stabilized-pentapod-egg")==1)
    report("cold "..tostring(stack and stack.spoil_percent))
    report("reserve "..got(storage.reserve,"ig-stabilized-pentapod-egg"))
    report("assays "..storage.assays[1].products_finished.." stale "..storage.stale[1].products_finished)
  end
  if t==3200 then
    assert(storage.rounds==2)
    assert(got(storage.early["assembling-machine-1"],"ig-stabilized-nutrients")==20)
    assert(got(storage.early.biochamber,"ig-stabilized-nutrients")==30)
    report("early fuel 20/30")
    report("sort "..storage.sort.products_finished.." "..serpent.line(storage.sort.get_output_inventory().get_contents()))
    assert(storage.sort.products_finished==20)
  end
  if t==6600 then
    for _,v in ipairs(storage.dryers) do
      local n=got(v.e,"ig-dried-"..v.crop)
      report(v.e.name.." dried "..v.crop.." "..n.." seeds "..got(v.e,"yumako-seed"))
      assert(n==50,v.e.name.." / "..v.crop)
    end
  end
  if t==6800 then
    for i,e in ipairs(storage.assays) do assert(e.products_finished==(i==20 and 73 or 75),e.products_finished) end
    for _,e in ipairs(storage.stale) do assert(e.products_finished==1) end
    local tech=game.forces.player.technologies
    assert(not tech["ig-secret"].researched and not tech["ig-uranium"].enabled and not tech["ig-preprocessing"].enabled)
    report("999 plus four bad kits and idle interval, both rewards hidden")
    local last=storage.assays[20]
    for _,name in ipairs(inputs) do give(last,name,1) end
    -- The force has 999 valid operations. At the next on_tick the iron
    -- bacterium will have aged 180 of 3,600 ticks, exactly 95% fresh.
    local iron=last.get_inventory(defines.inventory.crafter_input).find_item_stack("iron-bacteria")
    iron.spoil_tick=game.tick+1+3420
  end
  if t==7100 then
    local f=game.forces.player
    assert(f.technologies["ig-secret"].researched and f.technologies["ig-uranium"].researched and f.technologies["ig-preprocessing"].researched)
    local u=machine("ig-inoculate")
    give(u,"uranium-235",100)
    give(u,"nutrients",100)
    give(u,"iron-bacteria",50)
    give(u,"copper-bacteria",50)
    storage.u=u
    local open=machine("ig-open","assembling-machine-3")
    give(open,"ig-preserved-agricultural-science-pack",1,0.45)
    fill(open,"steam",50)
    storage.open=open
    local egg=machine("ig-mix-egg")
    give(egg,"jelly",24)
    give(egg,"yumako-mash",30)
    give(egg,"pentapod-egg",2)
    storage.egg=egg
    local finish=machine("ig-finish")
    finish.set_recipe("ig-finish","uncommon")
    assert(finish.get_inventory(defines.inventory.crafter_input).insert{name="ig-mixture",quality="uncommon",count=2}==2)
    storage.finish=finish
  end
  if t==7800 then
    local f=game.forces.player
    for _,v in ipairs(storage.restarts) do
      assert(got(v.b,"pentapod-egg")==2)
      report("restart "..v.source.." eggs "..got(v.b,"pentapod-egg"))
    end
    local restored=storage.open.get_output_inventory().find_item_stack("agricultural-science-pack")
    assert(restored and math.abs(restored.spoil_percent-0.45)<0.01)
    assert(got(storage.egg,"ig-mixture")==18)
    assert(storage.finish.get_output_inventory().get_item_count{name="bioflux",quality="uncommon"}==3)
    report("unseal preserves freshness, egg mixture 18, uncommon bioflux 3")
    for _,v in ipairs(storage.savers) do
      local win=v.get_output_inventory().find_item_stack("ig-preserved-agricultural-science-pack")
      assert((win and win.count or 0)+got(v,"spoilage")==20)
      if win then assert(math.abs(win.spoil_percent-0.4)<0.012) end
      report("preserve won "..(win and win.count or 0).." loss "..got(v,"spoilage"))
    end
    report("complete "..storage.assays[1].products_finished.." secret "..tostring(f.technologies["ig-secret"].researched).." dna "..tostring(f.technologies["ig-uranium"].researched).." mix "..tostring(f.technologies["ig-preprocessing"].researched))
  end
  if t==16400 then
    local out=storage.u.get_output_inventory()
    report("inoculation "..serpent.line(out.get_contents()))
    assert(got(storage.u,"ig-uranium-bacteria")==10)
    local c=machine("ig-cultivate")
    out.remove{name="ig-uranium-bacteria",count=1}
    give(c,"ig-uranium-bacteria",1)
    give(c,"bioflux",2)
    storage.c=c
  end
  if t==16800 then assert(got(storage.c,"ig-uranium-bacteria")==3) end
  if t==18800 then
    local all=0
    for _,id in ipairs{defines.inventory.crafter_output,defines.inventory.crafter_trash} do
      local inv=storage.c.get_inventory(id)
      if inv then all=all+inv.get_item_count("uranium-ore") end
    end
    report("ore after decay "..all)
    assert(all==3)
    report("PASS")
  end
end
return M
