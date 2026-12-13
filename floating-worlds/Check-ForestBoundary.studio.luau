local m=workspace.Worlds.WhisperingForest
local f=m:GetPivot()
local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances={m.ForestBoundary}
ray.RespectCanCollide=true
local n=0
for _,y in {-12,4,95,350} do
 for i=0,719 do
  local t=i*math.pi/360
  local hit=workspace:Raycast(f*Vector3.new(0,y,80),Vector3.new(math.sin(t),0,math.cos(t))*600,ray)
  assert(hit and hit.Distance>320)
  n+=1
 end
end
local gate=workspace:Raycast(m.ReturnGate.Position,-f.ZVector*60,ray)
assert(gate and gate.Distance>10)
assert(not workspace:Raycast(m.Arrival.Position,m.ReturnGate.Position-m.Arrival.Position,ray))
return tostring(n).." hits, gate clearance "..gate.Distance
