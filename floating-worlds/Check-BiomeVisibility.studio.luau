local scriptObj=game.StarterPlayer.StarterPlayerScripts:FindFirstChild("BiomeIsolation")
local src=scriptObj.Source
src=src:sub((src:find("local worlds",1,true)))
local run=assert(loadstring("local player,workspace,game=...\n"..src))
local player=Instance.new("Folder")
local worlds=Instance.new("Folder")
local lighting=Instance.new("Folder")
local atm=Instance.new("Atmosphere",lighting)
local original={atm.Density,atm.Color,atm.Haze}
local parts={}
for i=1,6 do
 local m=Instance.new("Model",worlds) m:SetAttribute("WorldId",i)
 local p=Instance.new("Part",m) p.LocalTransparencyModifier=.25
 local fx=Instance.new("ParticleEmitter",p)
 local gui=Instance.new("SurfaceGui",p)
 parts[i]=p
end
local scene=Instance.new("Folder")
local runtime=Instance.new("Model",scene) runtime.Name="PetHuntersMap"
worlds.Name="Worlds" worlds.Parent=runtime
local harbor=Instance.new("Folder",scene) harbor.Name="SkyHarbor"
local horizon=Instance.new("Model",harbor) horizon.Name="CloudHorizon"
local puff=Instance.new("Part",horizon)
run(player,scene,{GetService=function(_,key) assert(key=="Lighting") return lighting end})
for _,i in {0,1,0,2,0,3,0,4,0,5,0,6,0,1,3,6,0} do
 player:SetAttribute("CurrentWorldId",i)
 task.wait()
 assert(puff.LocalTransparencyModifier==(if i==0 then 0 else 1))
 if i==2 then
  horizon.Parent=nil task.wait()
  horizon.Parent=harbor task.wait()
  assert(puff.LocalTransparencyModifier==1)
 end
 for j,p in parts do
  local visible=i==j
  assert(p.LocalTransparencyModifier==(if visible then .25 else 1) and p.ParticleEmitter.Enabled==visible and p.SurfaceGui.Enabled==visible,tostring(i).." to "..j)
 end
 if i==0 then
  local new=Instance.new("Part",parts[4].Parent) task.wait() assert(new.LocalTransparencyModifier==1) new:Destroy()
 else
  local new=Instance.new("Part",parts[(i%6)+1].Parent)
  local here=Instance.new("Part",parts[i].Parent)
  task.wait()
  assert(new.LocalTransparencyModifier==1 and here.LocalTransparencyModifier==0)
  new.Parent=nil task.wait()
  assert(new.LocalTransparencyModifier==0)
  new:Destroy() here:Destroy()
 end
end
assert(atm.Density==original[1] and atm.Color==original[2] and atm.Haze==original[3])
scene:Destroy() lighting:Destroy() player:Destroy()
return "6 worlds, direct switches, streamed parts, effects and plaza isolation passed"
