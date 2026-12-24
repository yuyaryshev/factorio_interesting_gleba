local challenge={}
local ingredients={"agricultural-science-pack","pentapod-egg","bioflux","iron-bacteria"}
local assay="ig-assay"
local function register(entity)
  if entity and entity.valid and entity.name=="biochamber" then
    local bucket=storage.chambers[entity.unit_number%15]
    bucket[entity.unit_number]=entity
  end
end

function challenge.init()
  storage.progress=storage.progress or {}
  storage.sampling=storage.sampling or {}
  storage.chambers={}
  for i=0,14 do storage.chambers[i]={} end
  for _,s in pairs(game.surfaces) do
    for _,entity in pairs(s.find_entities_filtered{name="biochamber"}) do register(entity) end
  end
end
script.on_event({defines.events.on_built_entity,defines.events.on_robot_built_entity,
  defines.events.script_raised_built,defines.events.script_raised_revive},function(e) register(e.entity) end)

script.on_event(defines.events.on_entity_cloned,function(e) register(e.destination) end)

local function selected(entity)
  if not entity.valid then return false end
  local r,q=entity.get_recipe()
  if r and r.name=="ig-challenge" then return q.name end
end

-- Circuit networks can change the recipe without a GUI event. Check idle
-- chambers in staggered buckets. Only assay chambers need tick resolution.
local function sample(entity,quality,state)
  if entity.is_crafting() then return end
  local input=entity.get_inventory(defines.inventory.crafter_input)
  local ok=true
  for _,name in ipairs(ingredients) do
    local stack=input.find_item_stack{name=name,quality=quality}
    if not stack then
      input.remove{name=assay,quality=quality,count=1}
      state.fresh=false
      return
    end
    if stack.spoil_percent>0.05000001 then ok=false end
  end
  -- The one-slot marker prevents the machine from starting the next operation
  -- before all four stacks have been sampled, even with fast inserters.
  state.fresh=ok
  if not input.find_item_stack{name=assay,quality=quality} then
    input.insert{name=assay,quality=quality,count=1}
  end
end

script.on_event(defines.events.on_tick,function(event)
  local bucket=storage.chambers[event.tick%15]
  for id,entity in pairs(bucket) do
    if not entity.valid then
      bucket[id],storage.sampling[id]=nil,nil
    elseif not storage.sampling[id] and selected(entity) then
      storage.sampling[id]={}
    end
  end
  for id,state in pairs(storage.sampling) do
    local entity=storage.chambers[id%15][id]
    local quality=entity and selected(entity)
    if quality then sample(entity,quality,state) else storage.sampling[id]=nil end
  end
end)

local function reward(force,entity)
  force.script_trigger_research("ig-secret")
  force.technologies["ig-preprocessing"].enabled=true
  force.technologies["ig-uranium"].enabled=true
  force.script_trigger_research("ig-preprocessing")
  -- Positive production flow feeds the engine's craft-item research trigger.
  -- A lost sample must never require another challenge.
  force.get_item_production_statistics(entity.surface).on_flow("ig-dna",1)
  entity.surface.spill_item_stack{position=entity.position,stack={name="ig-dna",count=1},force=force,enable_looted=true}
  force.print({"ig.success"})
end

script.on_event(prototypes.recipe["ig-challenge"].on_crafted_event,function(e)
  if e.bonus then return end
  local state=storage.sampling[e.entity.unit_number]
  if not state or not state.fresh then return end
  state.fresh=false
  local force=e.entity.force
  local n=(storage.progress[force.index] or 0)+1
  if n>1000 then return end
  storage.progress[force.index]=n
  if n==1 or n%100==0 then force.print({"ig.progress",n}) end
  if n==1000 then reward(force,e.entity) end
end)
return challenge
