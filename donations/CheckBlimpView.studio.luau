local b=workspace:FindFirstChild("TopDonorsDisplay",true)
local m=b.Parent.TopMoneyLeaderboard
local o=b.Screen.Position:Lerp(m:GetPivot().Position,0.5)
o=Vector3.new(o.X,b.Screen:GetAttribute("PlazaY"),o.Z)
local rays=0
local blocked=0
for i=0,117 do
 local a=i*.017
 local radial=Vector3.new(math.cos(a),0,math.sin(a))
 local cam=o+Vector3.yAxis*60-radial*47
 for _,pair in {{47,84+2*math.sin(i*.08),25,15},{0,51,12.5,7.5}} do
  for x=-1,1 do for y=-1,1 do
   local pt=o+radial*pair[1]+Vector3.yAxis*(pair[2]+y*pair[4])+radial:Cross(Vector3.yAxis)*x*pair[3]
   local v=pt-cam
   local extent=v:Dot(radial)*math.tan(math.rad(28))
   assert(math.abs(v.Y)<extent and pair[3]<extent*1.6)
   local hit=workspace:Raycast(cam,v)
   if hit and hit.Instance.Transparency<1 then blocked+=1 end
   rays+=1
  end end
 end
end
assert(blocked==0, tostring(blocked).." blocked rays")
return rays
