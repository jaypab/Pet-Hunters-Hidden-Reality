local results={}
local mathUtil=assert(loadstring(game.ReplicatedStorage.PetHunters.CaptureMath.Source))()
for _,m in workspace.Worlds:GetChildren() do
 local wall=m:FindFirstChild("ForestBoundary") or m.BiomeBoundary
 local skyline=m:FindFirstChild("Cloudcrest") or m.Skyline
 local region=m.HuntingBounds
 local bounds={ReferenceFrame=region.CFrame,MinZ=-384,MaxZ=384,ShoreWidths=game.HttpService:JSONDecode(region:GetAttribute("ShoreWidths"))}
 assert(#wall:GetChildren()==96 and wall.ModelStreamingMode==Enum.ModelStreamingMode.Persistent)
 for _,p in wall:GetChildren() do
  assert(p.Anchored and p.CanCollide and p.Transparency==1 and p.Size.Y>=640)
 end
 local f=m:GetPivot()
 local ray=RaycastParams.new()
 ray.FilterType=Enum.RaycastFilterType.Include
 ray.FilterDescendantsInstances={wall}
 ray.RespectCanCollide=true
 local n,miss=0,0
 for _,y in {-12,4,95,350} do
  for i=0,719 do
   local t=i*math.pi/360
   local dir=Vector3.new(math.sin(t),0,math.cos(t))
   local hit=workspace:Raycast(f*Vector3.new(0,y,80),dir*600,ray)
   assert(hit and hit.Distance>320,m.Name.." guard")
   if y==4 and not mathUtil.InBounds(hit.Position-dir*1.1,bounds) then miss+=1 end
   n+=1
  end
 end
 local gate=workspace:Raycast(m.ReturnGate.Position,-f.ZVector*60,ray)
 assert(gate and gate.Distance>10)
 assert(mathUtil.InBounds(m.ReturnGate.Position,bounds) and mathUtil.InBounds(m.Arrival.Position,bounds))
 assert(not workspace:Raycast(m.Arrival.Position,m.ReturnGate.Position-m.Arrival.Position,ray))
 ray.FilterDescendantsInstances={skyline}
 local visible=0
 for _,p in {m.Arrival.Position,f.Position,m.ReturnGate.Position} do
  for i=1,360 do
   local t=math.rad(i)
   local hit=workspace:Raycast(p+Vector3.yAxis*10,Vector3.new(math.sin(t),0,math.cos(t))*1250,ray)
   if hit and hit.Instance.Transparency==0 then visible+=1 end
  end
 end
 table.insert(results,string.format("%s guard %d visible %d gate %.2f inside misses %d",m.Name,n,visible,gate.Distance,miss))
end
return table.concat(results,"\n")
