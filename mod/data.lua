local function art(name)
  return "__interesting-gleba__/graphics/icons/" .. name .. ".png"
end
local sizes = {
  ["mineral-fruit"]=320, ["press-cake"]=320, ["preserved-agricultural-science-pack"]=320,
  ["dried-yumako"]=300, ["dried-bioflux"]=300, ["stabilized-pentapod-egg"]=300,
  ["stabilized-nutrients"]=400, ["pectin-barrel"]=400
}
local function item(name, stack, life, decay, icon)
  local p = {type="item", name="ig-"..name, stack_size=stack, weight=1000,
    subgroup="agriculture-products", order="ig-"..name, default_import_location="gleba",
    icon=icon or art(name), icon_size=sizes[name] or 64,
    spoil_ticks=life, spoil_result=life and (decay or "spoilage")}
  data:extend{p}
  return p
end
local h = 60*60*60
item("mineral-fruit",100,10*h)
local seed = item("mineral-seed",50,nil,nil,"__space-age__/graphics/icons/yumako-seed.png")
seed.plant_result, seed.place_result = "ig-mineral-tree", "ig-mineral-tree"
seed.icons={{icon=seed.icon,tint={0.45,0.84,1}}, {icon="__base__/graphics/icons/iron-ore.png",scale=0.23,shift={7,7}}}
seed.icon=nil
item("press-cake",100)
item("dried-yumako",100)
item("dried-bioflux",100)
item("stabilized-pentapod-egg",20)
item("preserved-agricultural-science-pack",200,365*24*h)
local fuel = item("stabilized-nutrients",100,4*h)
data:extend{{type="fuel-category",name="ig-cold"}}
fuel.fuel_categories, fuel.fuel_value = {"ig-cold"}, "2MJ"
table.insert(data.raw["assembling-machine"].biochamber.energy_source.fuel_categories,"ig-cold")

local barrel = item("pectin-barrel",100)
local sample = item("sample",100,h,nil,art("pectin"))
sample.icon_size, sample.hidden = 300,true
data:extend{{type="fluid",name="ig-pectin",icon=art("pectin"),icon_size=300,
  default_temperature=25,base_color={0.82,0.34,0.12},flow_color={1,0.8,0.28},auto_barrel=false}}
local tool=table.deepcopy(data.raw["selection-tool"]["selection-tool"])
tool.name, tool.icon, tool.icon_size = "ig-applicator",barrel.icon,barrel.icon_size
tool.flags={"only-in-cursor","spawnable","not-stackable"}
tool.select={mode={"any-entity"},entity_type_filters={"plant"},border_color={1,0.7,0.2},cursor_box_type="copy"}
tool.alt_select=table.deepcopy(tool.select)
data:extend{tool,{type="shortcut",name="ig-grow",action="spawn-item",item_to_spawn=tool.name,
  icon=art("pectin-barrel"),small_icon=art("pectin-barrel"),icon_size=400,small_icon_size=400,technology_to_unlock="jellynut",order="ig-a"},
  {type="shortcut", name="ig-guide", action="lua", icon=art("mineral-fruit"),small_icon=art("mineral-fruit"),icon_size=320,small_icon_size=320,order="ig-b"}}

local function secret(name,icon,tint,life,decay)
  local p=item(name,100,life,decay,"__space-age__/graphics/icons/"..icon..".png")
  p.icons={{icon=p.icon,tint=tint}}
  p.icon=nil
  p.hidden_in_factoriopedia=true
  return p
end
secret("uranium-bacteria","iron-bacteria",{0.42,1,0.19},data.raw.item["iron-bacteria"].spoil_ticks/2,"uranium-ore")
secret("mixture","bioflux",{1,0.67,0.42},h)
local dna=secret("dna","iron-bacteria-cultivation",{0.45,1,0.32})
dna.hidden=true
local assay=item("assay",1,nil,nil,"__base__/graphics/icons/lab.png")
assay.hidden=true
require("prototypes.tree")
require("prototypes.recipes")
