local scripts={} for _,root in {game.ServerScriptService,game.ServerStorage.PetHunters,game.ReplicatedStorage.PetHunters,game.StarterPlayer.StarterPlayerScripts} do for _,s in root:GetDescendants() do if s:IsA("LuaSourceContainer") then scripts[s.Name]=s end end end local function run(src,...) return assert(loadstring(src))(...) end
local worlds=run(scripts.WorldConfig.Source)
local mathUtil=run(scripts.CaptureMath.Source)
local map={Worlds=workspace.Worlds}
local bind=scripts.ServerBootstrap.Source:match("%-%- Read geometry.-\nelse\n    local Design")
assert(bind)
bind=bind:split("\nelse")[1]:gsub("require%(shared.Config.WorldConfig%)","worlds"):gsub("require%(shared.CaptureMath%)","mathUtil"):gsub("workspace:SetAttribute","dummy:SetAttribute")
local dummy=Instance.new("Folder")
run("local map,worlds,mathUtil,dummy=...\n"..bind,map,worlds,mathUtil,dummy)
local ground=scripts.BiomeSpawnGround.Source:gsub("local map=workspace.PetHuntersMap","local map,catalog,util,dummy=..."):gsub("require%(shared.Config.WorldConfig%)","catalog"):gsub("require%(shared.CaptureMath%)","util"):gsub("points.Parent=map","points.Parent=dummy")
local g=run(ground,map,worlds,mathUtil,dummy)
local ray=RaycastParams.new() ray.FilterType=Enum.RaycastFilterType.Include ray.FilterDescendantsInstances=g.Floors
local overlap=OverlapParams.new() overlap.RespectCanCollide=true overlap.FilterType=Enum.RaycastFilterType.Include overlap.FilterDescendantsInstances=g.Scenery
local t={}
local cnt,ok={},{}
for _,m in g.Points:GetChildren() do
 local id=m:GetAttribute("WorldId") cnt[id]=(cnt[id] or 0)+1
 local hit=workspace:Raycast(m.Position+Vector3.yAxis*120,-Vector3.yAxis*260,ray)
 if hit and #workspace:GetPartBoundsInBox(CFrame.new(hit.Position+Vector3.yAxis*2),Vector3.new(6,3,6),overlap)==0 then ok[id]=(ok[id] or 0)+1 end
end
local pets=require(game.ReplicatedStorage.PetHunters.Config.PetConfig)
for i,c in ipairs(worlds) do
 local model=map.Worlds[c.InstanceName]
 local a=model.Arrival.Position
 assert(mathUtil.InBounds(a,c.Bounds),c.Name)
 for j,obj in ipairs(worlds) do if i~=j then assert(not mathUtil.InBounds(a,obj.Bounds)) end end
 local species=0
 for k in c.Weights do if pets[k] and pets[k].WorldId==i then species+=1 end end
 local hits=workspace:GetPartBoundsInBox(CFrame.new(a+Vector3.yAxis*3),Vector3.new(4,5,4),overlap)
 table.insert(t,c.Name.." sites "..tostring(cnt[i]).." clear "..tostring(ok[i]).." roster "..species.." arrival obstacles "..#hits)
end
dummy:Destroy()
return table.concat(t,"\n")
