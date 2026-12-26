local early="planet-discovery-gleba"
local bio={"organic"}
local both={"organic","advanced-crafting"}
local function solid(name,n,probability)
  return {type="item",name=name,amount=n or 1,independent_probability=probability}
end
local function fluid(name,n) return {type="fluid",name=name,amount=n} end
local function exact(name,n)
  local product=solid(name,n)
  product.ignored_by_productivity=product.amount
  product.always_fresh=true
  return product
end
local function unlock(tech,name)
  local effects=data.raw.technology[tech].effects
  effects[#effects+1]={type="unlock-recipe",recipe=name}
end
local function recipe(tech,name,categories,time,inputs,outputs,productive)
  local r={type="recipe",name="ig-"..name,categories=categories,enabled=false,
    subgroup="agriculture-processes",order="ig-"..name,allow_productivity=productive or false,
    auto_recycle=false,allow_decomposition=false,energy_required=time,
    ingredients=inputs,results=outputs,main_product=outputs[1].name,
    localised_name={"recipe-name.ig-"..name}}
  data:extend{r}
  if tech=="ig-uranium" or tech=="ig-preprocessing" then
    r.hidden_in_factoriopedia=true
    r.hide_from_signal_gui=true
  end
  if tech then unlock(tech,r.name) end
  return r
end

local fruit="ig-mineral-fruit"
local cold="ig-stabilized-nutrients"
local jar="ig-pectin-barrel"
-- Existing saves may have generated all nearby wetlands before the mod was installed.
recipe(early,"mineral-seed",{"crafting"},1,{
  solid("iron-ore",10),solid("copper-ore",10),solid("jellynut-seed")
},{exact("ig-mineral-seed")})

local split=recipe(early,"sort",{"advanced-crafting"},1,{solid(fruit)},{
  solid("coal",2,0.6),solid("stone",2,0.32),solid("iron-ore",2,0.26),
  solid("copper-ore",2,0.2),solid("sulfur",1,0.04),solid("uranium-ore",25,0.001)})
split.main_product=nil
split.icon,split.icon_size=data.raw.item[fruit].icon,320
local fresh=solid(cold,10)
fresh.always_fresh=true
recipe(early,"cold-fruit",both,4,{solid(fruit,2),solid("ice",8),solid("carbon",6)},{fresh},true)
recipe("jellynut","cold-pectin",both,4,{solid("nutrients",5),solid(jar),solid("ice",3),solid("carbon",2)},{table.deepcopy(fresh)},true)

local dry="ig-dried-yumako"
local stock="ig-dried-bioflux"
-- The primary product supplies the recipe icon, including for the two-output recipe.
recipe("yumako","dry-yumako",{"smelting"},2,{solid("yumako")},{solid(dry),solid("yumako-seed",1,0.02)},true)
recipe("bioflux","dry-bioflux",{"smelting"},2,{solid("bioflux")},{exact(stock)})
for _,v in ipairs{{"yumako",dry,5,5},{"bioflux",stock,5,10},{"jellynut","ig-press-cake",1,3}} do
  local r=recipe(v[1],"feed-"..v[1],both,2,{solid(v[2],v[3])},{solid("nutrients",v[4])},true)
  local source=data.raw.item[v[2]]
  r.icons={{icon=data.raw.item.nutrients.icon},{icon=source.icon,icon_size=source.icon_size,scale=15/source.icon_size,shift={8,7}}}
end
table.insert(data.raw.recipe["jellynut-processing"].results,solid("ig-press-cake",1,0.2))
for _,metal in ipairs{"iron","copper"} do
  local b=metal.."-bacteria"
  local product=solid(b,2)
  product.reset_freshness_on_craft=true
  local r=recipe("bacteria-cultivation",b,bio,4,{solid(b),solid(stock)},{product},true)
  r.surface_conditions=table.deepcopy(data.raw.recipe[b.."-cultivation"].surface_conditions)
end

-- A transient spoilable sample carries the jelly freshness through native crafting.
local mineral=solid(fruit)
mineral.spoil_weight=0
local pectin=recipe("jellynut","pectin",{"crafting-with-fluid","organic"},3,
  {solid("jelly",4),mineral,fluid("water",20)},{solid(jar,4),solid("ig-sample")})
pectin.raise_on_crafted=true
pectin.allow_quality=false
pectin.results[2].show_details_in_recipe_tooltip=false
recipe("jellynut","liquid",{"crafting-with-fluid","organic"},1,{solid(jar)},{fluid("ig-pectin",50)})
for _,crop in ipairs{"yumako","jellynut"} do
  local name="artificial-"..crop.."-soil"
  local soil=table.deepcopy(data.raw.recipe[name])
  soil.name="ig-"..name
  soil.localised_name={"recipe-name.ig-"..name}
  soil.auto_recycle=false
  table.insert(soil.ingredients,solid(jar,4))
  for _,product in ipairs(soil.results) do
    if product.name==name then product.amount=product.amount+2 end
  end
  data:extend{soil}
  unlock("artificial-soil",soil.name)
end
local egg="pentapod-egg"
local reserve="ig-stabilized-pentapod-egg"
recipe("biochamber","reserve",bio,20,{solid(egg,100),solid(jar,50)},{exact(reserve)})
recipe("biochamber","restart",bio,2,{solid(reserve)},{exact(egg)})

local agri="agricultural-science-pack"
local saved="ig-preserved-agricultural-science-pack"
local win,loss=solid(saved),solid("spoilage")
win.shared_probability={min=0,max=0.2}
loss.shared_probability={min=0.2,max=1}
win.ignored_by_productivity,loss.ignored_by_productivity=1,1
recipe(agri,"preserve",bio,3,{solid(agri),fluid("ig-pectin",200),fluid("sulfuric-acid",20)},{win,loss})
recipe(agri,"open",{"crafting-with-fluid","organic"},1,{solid(saved),fluid("steam",50)},{{type="item",name=agri,amount=1,ignored_by_productivity=1}})

local function technology(name,icon,parent,trigger,visible)
  data:extend{{type="technology",name=name,icon="__space-age__/graphics/technology/"..icon..".png",
    icon_size=256,prerequisites={parent},effects={},research_trigger=trigger,enabled=visible,visible_when_disabled=false}}
end
technology("ig-power","heating-tower","jellynut",{type="craft-item",item="jelly",count=1},true)
technology("ig-secret","agricultural-science-pack",agri,{type="scripted"},true)
technology("ig-uranium","bacteria-cultivation","ig-secret",{type="craft-item",item="ig-dna",count=1},false)
technology("ig-preprocessing","bioflux","ig-secret",{type="scripted"},false)
local assay=recipe(agri,"challenge",bio,4,
  {solid(agri),solid(egg),solid("bioflux"),solid("iron-bacteria"),solid("ig-assay")},{exact("spoilage")})
assay.ingredients[5].ignored_by_stats=1
assay.raise_on_crafted=true
assay.icon="__base__/graphics/icons/lab.png"
assay.allow_quality=false
assay.allow_inserter_overload=false
local u="ig-uranium-bacteria"
recipe("ig-uranium","inoculate",bio,300,{solid("uranium-235",100),solid("iron-bacteria",50),
  solid("copper-bacteria",50),solid("nutrients",100)},{exact(u,10)})
local culture=solid(u,3)
culture.reset_freshness_on_craft=true
recipe("ig-uranium","cultivate",bio,5,{solid(u),solid("bioflux",2)},{culture},true)
for _,add in ipairs{jar,egg} do
  local mixture=solid("ig-mixture",add==jar and 4 or 6)
  if add==jar then mixture.extra_count_fraction=0.4 end
  local r=recipe("ig-preprocessing","mix-"..(add==jar and "pectin" or "egg"),bio,4,
    {solid("jelly",12),solid("yumako-mash",15),solid(add)},{mixture},true)
  r.allow_quality=true
end
recipe("ig-preprocessing","finish",bio,2,{solid("ig-mixture")},{solid("bioflux")},true).allow_quality=true
