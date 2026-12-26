local r,item=data.raw.recipe,data.raw.item
local function find(list,name)
  for _,part in pairs(list) do if part.name==name then return part end end
  error("Missing "..name)
end
local function output(recipe,name) return find(r[recipe].results,name) end
local function input(recipe,name) return find(r[recipe].ingredients,name) end

local seed="ig-mineral-seed"
assert(#r[seed].ingredients==3 and #r[seed].results==1)
assert(input(seed,"iron-ore").amount==10 and input(seed,"copper-ore").amount==10)
assert(input(seed,"jellynut-seed").amount==1 and output(seed,seed).amount==1)
assert(r[seed].categories[1]=="crafting" and not r[seed].allow_productivity)
assert(item[seed].plant_result=="ig-mineral-tree")

local tree=data.raw.plant["ig-mineral-tree"]
assert(tree.growth_ticks==18000 and #tree.variations==8 and #tree.growth_variations==8)
for i,v in ipairs(tree.variations) do
  local orig=data.raw.plant["tree-plant"].variations[i]
  assert(v.trunk.layers[1].filename==orig.trunk.filename)
  assert(v.leaves.filenames[1]==orig.leaves.filenames[1])
  assert(v.overlay.frame_count==orig.leaves.frame_count)
  assert(v.shadow.filenames[1]==orig.shadow.filenames[1])
end
for _,base in ipairs{"yumako-tree","jellystem"} do
  assert(tree.harvest_emissions.spores==data.raw.plant[base].harvest_emissions.spores)
end
for _,crop in ipairs{"yumako","jellynut"} do
  local name="artificial-"..crop.."-soil"
  local alt="ig-"..name
  for _,ingredient in ipairs(r[name].ingredients) do
    assert(input(alt,ingredient.name).amount==ingredient.amount)
  end
  assert(input(alt,"ig-pectin-barrel").amount==4)
  assert(output(alt,name).amount==output(name,name).amount+2)
end
for _,crop in ipairs{"yumako","bioflux"} do
  local recipe=r["ig-dry-"..crop]
  assert(#recipe.categories==1 and recipe.categories[1]=="smelting")
  assert(recipe.main_product=="ig-dried-"..crop and not recipe.icon and not recipe.icons)
end
assert(item["ig-mineral-fruit"].spoil_ticks==2160000)
assert(item["ig-stabilized-nutrients"].spoil_ticks==864000)
for _,name in ipairs{"dried-yumako","dried-bioflux","press-cake","stabilized-pentapod-egg","mineral-seed","pectin-barrel"} do
  assert(not item["ig-"..name].spoil_ticks)
end
assert(input("ig-sort","ig-mineral-fruit").amount==1)
local ore=output("ig-sort","uranium-ore")
assert(ore.independent_probability==0.001 and ore.amount==25)
for _,p in pairs(r["ig-sort"].results) do assert(p.independent_probability and not p.shared_probability) end
for _,name in ipairs{"yumako-processing","ig-dry-yumako"} do
  assert(output(name,"yumako-seed").independent_probability==0.02)
end
assert(output("jellynut-processing","ig-press-cake").independent_probability==0.2)
assert(output("ig-feed-jellynut","nutrients").amount==3)
assert(input("ig-pectin","ig-mineral-fruit").amount==1)
assert(output("bioflux","bioflux").amount==4)
assert(output("nutrients-from-bioflux","nutrients").amount==40)
assert(output("ig-feed-bioflux","nutrients").amount==10)
local win=output("ig-preserve","ig-preserved-agricultural-science-pack")
local lose=output("ig-preserve","spoilage")
assert(win.shared_probability.min==0 and win.shared_probability.max==0.2)
assert(lose.shared_probability.min==0.2 and lose.shared_probability.max==1)
for _,v in ipairs{win,lose,output("ig-reserve","ig-stabilized-pentapod-egg"),output("ig-restart","pentapod-egg")} do
  assert(v.amount==1 and v.ignored_by_productivity==1)
end
for _,name in ipairs{"ig-mix-pectin","ig-mix-egg","ig-finish"} do
  assert(r[name].allow_productivity and r[name].allow_quality and r[name].auto_recycle==false)
end
local mix=output("ig-mix-pectin","ig-mixture")
assert(mix.amount==4 and mix.extra_count_fraction==0.4)
assert(output("ig-mix-egg","ig-mixture").amount==6)
for name,recipe in pairs(r) do
  local flux=false
  for _,ing in ipairs(recipe.ingredients or {}) do
    assert(ing.name~="ig-stabilized-nutrients" or recipe.hidden,name)
    if ing.name=="bioflux" then flux=true end
  end
  if flux then
    for _,product in ipairs(recipe.results or {}) do assert(product.name~="ig-mixture",name) end
  end
end
log("IG-prototype checks passed")
