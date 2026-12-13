if workspace.SkyHarbor.CloudHorizon:GetAttribute("Valley") then
local hub=workspace.SkyHarbor
local ring=hub.CloudHorizon
assert(ring:GetAttribute("Valley") and ring.ModelStreamingMode==Enum.ModelStreamingMode.Atomic)
local center=Vector3.new(3650,779,1190)
local peaks={}
local top=0
local nearest=math.huge
for _,p in ring:GetChildren() do
 assert(p:IsA("BasePart") and p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery)
 if p.Name=="Blue range" then table.insert(peaks,p) end
 if p.Name~="Mist" then
  top=math.max(top,p.Position.Y-center.Y+p.Size.Y/2)
  nearest=math.min(nearest,((p.Position-center)*Vector3.new(1,0,1)).Magnitude-p.Size.Magnitude/2)
 end
end
local minHeight=math.huge
local count=0
for i=0,1439 do
 local t=math.rad(i/4)
 local probe=center+Vector3.new(math.cos(t),0,math.sin(t))*709
 local h=-math.huge
 for _,p in peaks do
  local v=p.CFrame:PointToObjectSpace(probe)
  if math.abs(v.X)<p.Size.X/2 and math.abs(v.Z)<p.Size.Z/2 and v.Y<p.Size.Y/2 and p.Position.Y-p.Size.Y/2<center.Y-70 then
   h=math.max(h,p.Position.Y+p.Size.Y/2-center.Y)
  end
 end
 minHeight=math.min(h,minHeight)
 if h>game.StarterPlayer.CameraMaxZoomDistance+20 then count+=1 end
end
return string.format("%d/1440 angles covered. Lowest coverage %.1f, peak %.1f, nearest conservative clearance %.1f, zoom %d",count,minHeight,top,nearest,game.StarterPlayer.CameraMaxZoomDistance)
end
local hub=workspace.SkyHarbor
local ring=hub.CloudHorizon
local center=Vector3.new(3650,779,1190)
local clouds={}
local top=0
for _,p in ring:GetChildren() do
 assert(not p.CanCollide and not p.CanQuery and not p.CanTouch)
 if p.Name=="Cloud" then
  local cf=p.CFrame
  table.insert(clouds,{cf.Position-center,cf.XVector*2/p.Size.X,cf.YVector*2/p.Size.Y,cf.ZVector*2/p.Size.Z})
  top=math.max(top,p.Position.Y-center.Y+p.Size.Y/2)
 end
end
local function covered(q)
 for _,v in clouds do
  local a=q-v[1]
  if a:Dot(v[2])^2+a:Dot(v[3])^2+a:Dot(v[4])^2<=1 then return true end
 end
 return false
end
local n,holes,lower=0,0,0
for i=1,360 do
 local t=math.rad(i)
 local dir=Vector3.new(math.cos(t),0,math.sin(t))
 for y=-60,180,10 do
  n+=1
  if not covered(dir*370+Vector3.yAxis*y) then holes+=1 end
 end
 for x=156,366,10 do
  if not covered(dir*x-Vector3.yAxis*60) then lower+=1 end
 end
end
return string.format("peak %.1f, %d horizon samples, %d gaps, %d lower gaps, zoom %.0f",top,n,holes,lower,game.StarterPlayer.CameraMaxZoomDistance)
