-- Enchanted Forest only. Run in Edit after SkyCliffs.
local apply=false
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local m=workspace.Worlds.WhisperingForest
assert(m:GetAttribute("WorldId")==1 and m.SkyCliffs and not m:FindFirstChild("Cloudcrest"))
local f=m:GetPivot()
local g=Instance.new("Model")
g.Name="Cloudcrest"
g.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
local V,C=Vector3.new,CFrame.new
local rng=Random.new(8503)
local function r(a,b) return rng:NextNumber(a,b) end
local function hue(hex,t)
 return Color3.fromHex(hex):Lerp(if t>0 then Color3.fromHex("e2fbff") else Color3.fromHex("1e2840"),math.abs(t))
end
local function make(cf,name,x,y,z,w,h,d,color,solid)
 local p=Instance.new("Part")
 p.Name=name p.Size=V(w,h,d)
 p.Anchored=true p.CanCollide=solid==true p.CanQuery=p.CanCollide p.CanTouch=false
 p.CFrame=cf*C(x,y+h/2,z)
 p.Color=color p.Material=Enum.Material.SmoothPlastic
 p.Parent=g
 return p
end
local function cloud(cf,x,y,z,k)
 local p=make(cf,"Canopy mist",x,y,z,99*k,41*k,60*k,hue("f1fcff",0))
 local mesh=Instance.new("SpecialMesh")
 mesh.MeshType=Enum.MeshType.Sphere
 mesh.Parent=p
 p.CastShadow=false p.Transparency=.34
end
local function frame(t)
 local v=V(math.sin(t),0,math.cos(t))
 return f*CFrame.fromMatrix(V(v.X*511,0,80+v.Z*426),V(v.Z,0,-v.X),V(0,1,0),v)
end
local function crest(cf,x,y,z,w,d)
 local top=make(cf,"Moss crown",x,y-4,z,w+2,6,d+2,hue("76bc32",r(-.14,.14)),true)
 top.TopSurface=Enum.SurfaceType.Studs
 for j=1,rng:NextInteger(1,4) do
  local length=r(6,31)
  make(cf,"Hanging vine",x+r(-.43,.43)*w,y-length,z-d/2-1,r(1.4,4.3),length,3,hue("62aa27",r(-.34,.12)))
 end
end
local function peak(cf,x,z,w,d,h)
 local base=-39
 local levels=if h>135 then 4 else 3
 for k=1,levels do
  local top=if k==levels then h else h*(k/levels)^.81
  local a=1-(k-1)*.164
  make(cf,"Pillar",x,base,z,w*a,top-base,d*a,hue("657499",r(-.31,.13)),true)
  if k==levels or k==levels-1 then crest(cf,x,top,z,w*a,d*a) end
  base=top-.2
 end
end
for i=0,71 do
 local t=i*math.pi/36
 local cf=frame(t)
 local back=(1+math.cos(t))*.5
 local swell=math.sin(t*5+.7)*.52+math.sin(t*9)*.27+math.cos(t*13)*.21
 local h=54+back*102+(32+back*58)*swell+r(-8,14)
 h=math.max(43,h)
 local d=r(84,102)
 make(cf,"Rim",0,-71,0,62,h+71,d,hue("485777",r(-.2,.09)),true)
 crest(cf,0,h,0,62,d)
 make(cf,"Undercut",0,-103,-22,52,48,65,hue("374464",r(-.23,.11)))
 if i%2==0 then peak(cf,r(-12,12),15,r(66,105),r(66,99),h*r(1.13,1.48)) end
 if i%3==1 then
  peak(cf,0,-38,r(33,59),44,h*r(.38,.73))
 end
 if i%4==0 and i%12~=4 then
  for j=-2,2 do cloud(cf,j*24,h*.57+r(-19,11),-56+r(-6,7),r(.53,1.02)) end
 end
 if i%5==2 then
  local k=r(.58,1.24)
  make(cf,"High pine",0,h,0,5*k,21*k,5*k,hue("674330",0))
  for j=0,2 do
   local w=(29-j*7)*k
   make(cf,"High canopy",0,h+(12+j*7)*k,0,w,9*k,w,hue("329042",j*.109))
  end
 end
end
-- Water drops down the inside of the back ridge and spills off the outer cliffs.
for _,i in {8,56,33,40} do
 local cf=frame(i*math.pi/36)
 local inside=i==8 or i==56
 local sign=if inside then -1 else 1
 local y=if inside then 80 else 29
 local bottom=if inside then 0 else -142
 local z=sign*55
 make(cf,"Spring ledge",0,y-7,z,34,7,24,hue("495b7e",0),true)
 make(cf,"Spring",0,y,z,23,1,27,hue("41d7fb",0))
 for j=-3,3 do
  local p=make(cf,"Cascade",j*3.1,bottom,sign*68,3.18,y-bottom+1,3,hue("26bfff",r(.04,.76)))
  p.Transparency=.14 p.CastShadow=false
 end
 for j=1,7 do cloud(cf,r(-12,12),bottom-3,sign*68+r(-5,5),r(.1,.24)) end
end
for i=0,71 do
 local cf=frame(i*math.pi/36)
 local back=(1+math.cos(i*math.pi/36))*.5
 if i~=33 and i~=40 then
  local w=r(23,55)
  local h=r(14,61)+back*r(0,64)
  local base=-r(30,102)
  make(cf,"Outer fluting",0,base,46,w,h-base,42,hue("68749a",r(-.36,.08)),true)
  crest(cf,0,h,46,w,42)
  make(cf,"Spur",0,base-r(16,31),38,w*.71,34,31,hue("434f72",r(-.18,.1)))
 end
 if i~=8 and i~=56 and math.abs(i-36)>2 then
  local h=r(22,72)+back*r(5,100)
  local w=r(18,40)
  local z=-r(43,61)
  make(cf,"Inner fluting",0,-5,z,w,h+5,32,hue("7483a2",r(-.33,.13)),true)
  crest(cf,0,h,z,w,32)
 end
 if i%7==1 then
  for j=-2,2 do cloud(cf,j*24,r(-93,-65),66,r(.52,1.04)) end
 end
end
local count=#g:GetChildren()
if not apply then g:Destroy() return count end
g.Parent=m
game:GetService("ChangeHistoryService"):SetWaypoint("Enchanted Forest mountain perimeter")
return count
