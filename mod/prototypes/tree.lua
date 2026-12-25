local tree=table.deepcopy(data.raw.plant["tree-plant"])
tree.name="ig-mineral-tree"
tree.localised_name=nil
tree.growth_ticks=5*60*60
tree.harvest_emissions=table.deepcopy(data.raw.plant["yumako-tree"].harvest_emissions)
tree.minable.results={
  {type="item",name="wood",amount=60},
  {type="item",name="ig-mineral-fruit",amount=50},
  {type="item",name="ig-mineral-seed",amount=1}
}
tree.icons={{icon=tree.icon},{icon="__base__/graphics/icons/copper-ore.png",scale=0.24,shift={7,7}}}
tree.icon=nil
tree.surface_conditions={{property="pressure",min=2000,max=2000}}
tree.collision_mask={layers={object=true,player=true,train=true,is_object=true,is_lower_object=true}}
tree.autoplace={
  control="gleba_plants",order="a[tree]-a[mineral]",
  tile_restriction={"wetland-blue-slime"},
  probability_expression="min(0.13, 0.19 * (gleba_plants_noise_b - 0.48) * control:gleba_plants:size)",
  richness_expression=1
}
-- Give the scattered ores contrast against the surrounding canopy.
tree.map_color={0.17,0.42,0.50,0.40}
tree.agricultural_tower_tint={primary={0.35,0.72,1},secondary={1,0.42,0.15}}
tree.colors={{1,1,1}}
for _,v in ipairs(tree.variations) do
  -- Same frame offsets, scale and anchor as the leaves. Keep the original growth
  -- deformation maps, shadows, trunk and leaves entirely in Space Age.
  local bough=table.deepcopy(v.trunk)
  bough.filename="__interesting-gleba__/graphics/bough.png"
  v.trunk={layers={v.trunk,bough}}
  v.overlay=table.deepcopy(v.leaves)
  for n in ipairs(v.overlay.filenames) do
    local suffix=n==1 and "" or "-"..n
    v.overlay.filenames[n]="__interesting-gleba__/graphics/branch"..suffix..".png"
  end
end
data:extend{tree}
-- Vanilla resource placement removes nearby trees. Scope this exception to the
-- four trace deposits, leaving every vanilla ore patch untouched.
local trace_colors={
  ["iron-ore"]={0.61,0.88,1},
  ["copper-ore"]={1,0.43,0.12},
  coal={0.045,0.04,0.075},
  stone={1,0.85,0.38}
}
for name,color in pairs(trace_colors) do
  local ore=table.deepcopy(data.raw.resource[name])
  ore.name="ig-trace-"..name
  ore.localised_name={"entity-name."..name}
  ore.autoplace=nil
  ore.tree_removal_probability=0
  ore.cliff_removal_probability=0
  ore.hidden_in_factoriopedia=true
  ore.map_grid=false
  ore.map_color=color
  data:extend{ore}
end
data.raw.planet.gleba.map_gen_settings.autoplace_settings.entity.settings[tree.name]={}
