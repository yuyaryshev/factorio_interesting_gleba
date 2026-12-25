local M=require("machines")
local F=require("field")
local function report(s) log("IG-"..s) end
script.on_init(function()
  local s=game.planets.gleba.create_surface()
  s.request_to_generate_chunks({0,0},10)
  s.force_generate_chunk_requests()
  storage.s=s
end)
local function plot(s)
  local tiles={}
  for x=-24,24 do for y=-20,20 do
    tiles[#tiles+1]={name="wetland-blue-slime",position={x,y}}
  end end
  for _,e in pairs(s.find_entities_filtered{area={{-26,-22},{26,22}}}) do e.destroy() end
  s.destroy_decoratives{area={{-26,-22},{26,22}}}
  s.set_tiles(tiles,true)
  s.freeze_daytime=true
  s.daytime=0
  for n=1,8 do
    local t=s.create_entity{name="ig-mineral-tree",position={((n-1)%4)*7-10,math.floor((n-1)/4)*8-2},force="neutral"}
    t.graphics_variation=n
    assert(t.graphics_variation==n)
    t.tick_grown=game.tick
    report("variation "..n.." actual="..tostring(t.graphics_variation))
  end
end
script.on_event(defines.events.on_tick,function(e)
  local s=storage.s
  if e.tick==1 then
    local trees=s.find_entities_filtered{name="ig-mineral-tree"}
    local specimen
    local nearby, deposits,amount=0,0,0
    local traces={"ig-trace-coal","ig-trace-stone","ig-trace-iron-ore","ig-trace-copper-ore"}
    local centres={}
    for _,t in ipairs(trees) do
      local p=t.position
      if p.x^2+p.y^2<=320^2 then
        nearby=nearby+1
        specimen=specimen or t
        assert(s.get_tile(p).name=="wetland-blue-slime")
        local x,y=math.floor(p.x)+0.5,math.floor(p.y)+0.5
        for _,ore in pairs(s.find_entities_filtered{type="resource",position={x,y}}) do
          centres[x..","..y]=ore.name
          assert(ore.amount>=1 and ore.amount<=9 and ore.name:find("ig-trace-",1,true),ore.name.." "..ore.amount)
          deposits=deposits+1
        end
      end
    end
    assert(nearby==deposits and nearby>0)
    local outer=0
    local occupied={}
    for _,ore in pairs(s.find_entities_filtered{name=traces}) do
      local p=ore.position
      local key=p.x..","..p.y
      assert(not occupied[key],"overlapping ores")
      occupied[key]=true
      local best=math.huge
      for x=-3,3 do for y=-3,3 do
        if centres[(p.x+x)..","..(p.y+y)]==ore.name then best=math.min(best,x*x+y*y) end
      end end
      assert(best<=9,"ore outside three-tile radius "..key)
      if best==9 then outer=outer+1 end
      amount=amount+ore.amount
    end
    assert(outer>0 and amount>nearby and amount<=9*nearby)
    report("trees="..#trees.." nearby="..nearby.." centres="..deposits.." amount="..amount.." at radius 3="..outer)
    F.start(s,specimen)
    plot(s)
    F.tower(s)
    if #game.connected_players==0 then M.start() end
  elseif e.tick==60 then
    report("players "..#game.connected_players)
    if #game.connected_players>0 then
      game.take_screenshot{surface=s,position={0,0},resolution={1792,1060},zoom=2,daytime=0,hide_clouds=true,hide_fog=true,path="trees.png",force_render=true}
    end
    assert(storage.tower.valid)
  elseif e.tick==80 or e.tick==100 then
    for _,tree in ipairs(s.find_entities_filtered{name="ig-mineral-tree",area={{-22,-18},{22,18}}}) do
      tree.tick_grown=game.tick+(e.tick==80 and 9000 or 14500)
    end
  elseif (e.tick==90 or e.tick==110) and #game.connected_players>0 then
    game.take_screenshot{surface=s,position={0,0},resolution={1344,790},zoom=1.5,daytime=0,hide_clouds=true,hide_fog=true,path="growth"..e.tick..".png",force_render=true}
  end
  if storage.machines then M.tick(e.tick) end
  if storage.tower then F.tick(e.tick) end
end)
