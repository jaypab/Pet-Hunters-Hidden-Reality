local apply=false
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local m=workspace.Worlds.WhisperingForest
local f=m:GetPivot()
local region=m.HuntingBounds
assert(m.Cloudcrest and not m:FindFirstChild("ForestBoundary"))
assert((region.Position-f:PointToWorldSpace(Vector3.new(0,0,80))).Magnitude<.1 and region.Size.Z==768)
local wall=Instance.new("Model")
wall.Name="ForestBoundary"
wall.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
local function point(i)
 local t=i*math.pi/48
 local c=math.cos(t)
 return Vector3.new(414*math.sin(t),0,80+338*c-16*math.max(0,-c)^20)
end
local rows={}
for i=1,192 do rows[i]={-1,-1} end
for i=0,95 do
 local a,b=point(i),point(i+1)
 local center=(a+b)/2
 local p=Instance.new("Part")
 p.Name="Cliff guard"
 p.Anchored=true p.Transparency=1 p.CastShadow=false
 p.CanCollide=true p.CanTouch=false
 p.Size=Vector3.new((b-a).Magnitude+2,640,4)
 p.CFrame=f*CFrame.fromMatrix(center+Vector3.yAxis*240,(b-a).Unit,Vector3.yAxis)
 p.Parent=wall
 if i<48 then
  for j,row in rows do
   local z=80-384+(j-.5)*4
   if z>=b.Z and z<=a.Z then
    local limit=math.floor(a.X+(b.X-a.X)*(z-a.Z)/(b.Z-a.Z))
    rows[j]={limit,limit}
   end
  end
 end
end
local min=math.huge
for _,p in m.Cloudcrest:GetChildren() do
 if not p.CanCollide then continue end
 for x=-1,1,.25 do for z=-1,1,2 do
  local v=f:PointToObjectSpace(p.CFrame*Vector3.new(x*p.Size.X/2,0,z*p.Size.Z/2))
  local row=rows[math.floor((v.Z-80+384)/4)+1]
  if row and row[1]>0 then min=math.min(min,math.abs(v.X)-row[1]) end
 end end
end
local json=game.HttpService:JSONEncode(rows)
if not apply then wall:Destroy() return min end
region:SetAttribute("PreGuardWidths",region:GetAttribute("ShoreWidths"))
region:SetAttribute("ShoreWidths",json)
wall.Parent=m
game:GetService("ChangeHistoryService"):SetWaypoint("Forest cliff guard")
return #wall:GetChildren()
