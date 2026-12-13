local hub=workspace.SkyHarbor
local o=Vector3.new(3650,779,1190)
local wall=hub.PlazaBoundary
assert(#wall:GetChildren()==6 and wall.ModelStreamingMode==Enum.ModelStreamingMode.Persistent)
local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances={wall}
ray.RespectCanCollide=true
local hits=0
for _,p in wall:GetChildren() do assert(p.CanCollide and p.Anchored and p.Transparency==1) end
for _,h in {-10,4,40,400} do
 for i=0,719 do
  local t=math.pi*i/360
  local hit=workspace:Raycast(o+Vector3.yAxis*h,Vector3.new(math.cos(t),0,math.sin(t))*180,ray)
  assert(hit and hit.Distance>135.8 and hit.Distance<158)
  hits+=1
 end
end
local overlap=OverlapParams.new()
overlap.FilterType=Enum.RaycastFilterType.Include
overlap.FilterDescendantsInstances={workspace.PlayerPlots,workspace.TrainingStations,workspace.AirbornePracticeStations,workspace.Lobby,workspace.Portals,workspace["05 Plaza Plots and Promenade"]}
local overlaps=0
for _,p in wall:GetChildren() do overlaps+=#workspace:GetPartBoundsInBox(p.CFrame,p.Size,overlap) end
local clouds={}
for _,p in hub.Sanctuary:GetChildren() do
 assert(not p.CanCollide)
 if p.Name=="Cloud" then table.insert(clouds,p) end
end
local covered=0
for _,h in {4,10,15} do
 for i=0,719 do
  local t=math.pi*i/360
  local dir=Vector3.new(math.cos(t),0,math.sin(t))
  for _,p in clouds do
   local start=p.CFrame:PointToObjectSpace(o+Vector3.yAxis*h)*2/p.Size
   local delta=p.CFrame:VectorToObjectSpace(dir)*2/p.Size
   local s=-start:Dot(delta)/delta:Dot(delta)
   if s>0 and (start+delta*s).Magnitude<1 then covered+=1 break end
  end
 end
end
return string.format("%d guard rays, %d overlaps, %d of 2160 cloud rays",hits,overlaps,covered)
