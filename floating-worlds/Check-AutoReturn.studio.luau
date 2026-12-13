local src=game.ServerScriptService.PetHunters.Services.WorldService.Source
local a=assert(src:find("local function insideGate",1,true))
local b=assert(src:find("function Service:Init()",a,true))
local run=assert(loadstring([[
local models,center=...
local workspace={PetHuntersMap={Worlds=models,Portals={WorldTerminal={Position=center}}}}
local Worlds,returns,pending={},{},{}
local Service={IsReady=function() return true end}
local profile={UnlockedWorlds={}}
local Data={Get=function() return profile end}
local p={GetAttribute=function(self) return self.id end}
local Players={GetPlayers=function() return {p} end}
local root={}
local function livingRoot() return root end
local tick
local RunService={Heartbeat={Connect=function(_,cb) tick=cb return true end}}
local task={spawn=function(fn,...) fn(...) end}
local count=0
local function transfer(player,dest,id,origin,range)
 assert(player==p and id==0 and (dest.Position-center-Vector3.new(0,0,9)).Magnitude<.01)
 assert((root.Position-origin).Magnitude<range)
 pending[p]=true
 count+=1
end
for _,model in models:GetChildren() do Worlds[model:GetAttribute("WorldId")]={InstanceName=model.Name} end
]]..(src:sub(a,b-1):gsub("prompt.Enabled=false","assert(not prompt.Enabled)"))..[[
bindReturns()
for id,world in Worlds do
 local model=models[world.InstanceName]
 local g=model.ReturnGate
 p.id=id
 pending[p]=nil
 local previous=count
 root.Position=g.Position
 tick(.06)
 profile.UnlockedWorlds[tostring(id)]=true
 root.Position=model.Arrival.Position+Vector3.yAxis*3
 tick(.06)
 for _,v in {Vector3.new(7,0,0),Vector3.new(-7,0,0),Vector3.new(0,0,4),Vector3.new(0,11,0)} do
  root.Position=g.CFrame*v
  tick(.06)
 end
 assert(count==previous,model.Name)
 root.Position=g.CFrame*Vector3.new(0,-.3,1)
 tick(.06) tick(.06)
 assert(count==previous+1,model.Name)
end
return count
]]))
for _,model in workspace.Worlds:GetChildren() do
 assert(not model.ReturnGate.ReturnToPlaza.Enabled)
end
return run(workspace.Worlds,workspace.Portals.WorldTerminal.Position)
