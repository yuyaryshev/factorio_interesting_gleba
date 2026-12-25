local ores={"iron-ore","copper-ore","coal","stone"}
local directions={{1,0},{0,1},{-1,0},{0,-1}}
local radius=3

-- Work in local tile coordinates. Never write across the chunk boundary:
-- a later chunk must not replace mined-out deposits in an earlier one.
local function spread(patch,place,free)
  local first=math.random(4)
  for i=0,3 do
    local dir=directions[(first+i-1)%4+1]
    local dx,dy=dir[1],dir[2]
    local function cell(distance,side)
      return patch.x+distance*dx-side*dy,patch.y+distance*dy+side*dx
    end
    if free(cell(1,0)) and free(cell(2,0)) and free(cell(3,0)) then
      for j=1,radius do place(patch.name,cell(j,0)) end
      -- Widen the vein without exceeding three tiles or nine units per tree.
      local sides={{0,-1},{0,1},{1,-1},{1,1},{2,-1},{2,1}}
      for j=1,patch.size-4 do
        local offset=table.remove(sides,math.random(#sides))
        local x,y=cell(offset[1],offset[2])
        if free(x,y) then place(patch.name,x,y) end
      end
      return
    end
  end
end

return function(e)
  local s,p=e.surface,e.position
  if not s.planet or s.planet.name~="gleba" or p.x < -10 or p.x>=10 or p.y < -10 or p.y>=10 then return end
  local trees=s.find_entities_filtered{area=e.area,name="ig-mineral-tree"}
  if #trees==0 then return end
  local left,top=p.x*32,p.y*32
  local occupied,patches={},{}
  local function free(x,y)
    return x>=0 and x<32 and y>=0 and y<32 and not occupied[x+32*y]
  end
  local function place(name,x,y)
    s.create_entity{name=name,position={left+x+0.5,top+y+0.5},amount=1}
    occupied[x+32*y]=true
  end
  for _,ore in pairs(s.find_entities_filtered{area=e.area,type="resource"}) do
    local x,y=math.floor(ore.position.x)-left,math.floor(ore.position.y)-top
    if free(x,y) then occupied[x+32*y]=true end
  end
  -- Reserve every trunk before the first vein can reach a neighbouring tree.
  for _,tree in pairs(trees) do
    local pos=tree.position
    local x,y=math.floor(pos.x)-left,math.floor(pos.y)-top
    if free(x,y) and pos.x^2+pos.y^2<=320^2 and s.get_tile(pos).name=="wetland-blue-slime" then
      local patch={x=x,y=y,name="ig-trace-"..ores[math.random(4)],size=math.max(4,math.random(1,9))}
      place(patch.name,x,y)
      patches[#patches+1]=patch
    end
  end
  for _,patch in ipairs(patches) do spread(patch,place,free) end
end
