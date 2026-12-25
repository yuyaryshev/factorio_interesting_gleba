-- Smelting yumako can return a seed alongside the dried fruit. Leave
-- non-smelting furnaces (e.g. recyclers) and larger inventories untouched.
for _,furnace in pairs(data.raw.furnace) do
  for _,category in ipairs(furnace.crafting_categories) do
    if category=="smelting" then
      furnace.result_inventory_size=math.max(2,furnace.result_inventory_size)
    end
  end
end
