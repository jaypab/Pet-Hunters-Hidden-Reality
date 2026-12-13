-- Outer cloud backdrop for the full plaza camera range.
local apply=false
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local hub=workspace.SkyHarbor
assert(hub.Sanctuary and hub.PlazaBoundary and not hub:FindFirstChild("CloudHorizon"))
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local origin=C(3650,779,1190)
local rng=Random.new(15071)
local function r(a,b) return rng:NextNumber(a,b) end
local g=Instance.new("Model")
g.Name="CloudHorizon"
g.ModelStreamingMode=Enum.ModelStreamingMode.Atomic

local function part(name,f,x,y,z,w,h,d,col)
 local p=Instance.new("Part")
 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
 p.Name=name p.Size=V(w,h,d) p.CFrame=f*C(x,y,z)
 p.Color=Color3.fromHex(col) p.Material=Enum.Material.SmoothPlastic
 p.Parent=g return p
end
local function puff(f,x,y,z,w,h,d,col)
 local p=part("Cloud",f,x,y,z,w,h,d,col)
 p.CastShadow=false
 local mesh=Instance.new("SpecialMesh") mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=p
end
local function tree(f,x,y,z,k)
 part("Trunk",f,x,y+4*k,z,2*k,9*k,2*k,"925638")
 for i=0,3 do
  local top=i==3
  local size=(if top then 6 else 7)*k
  local a=2.09*i
  local X=x+(if top then 0 else math.sin(a)*3*k)
  local Z=z+(if top then 0 else math.cos(a)*3*k)
  part("Canopy",f,X,y+(if top then 12 else 8.6)*k,Z,size,5*k,size,({"51ac28","70ca2e","4ba434","9bdc32"})[i+1]).TopSurface=Enum.SurfaceType.Studs
 end
end
local function crystal(f,x,y,z,k)
 for i=-1,1 do
  local h=(if i==0 then 9 else 5)*k
  local base=f*C(x+i*2*k,y,z+i*i*k)*A(0,.6,-i*.36)
  local p=part("Crystal",base,0,h*.5,0,2.1*k,h,2.1*k,"16c4ff")
  p.Material=Enum.Material.Glass p.Transparency=.12
  part("Core",base,0,h*.5,0,1*k,h,1*k,"64faff").Material=Enum.Material.Neon
  part("Facet",base,0,h,0,1.52*k,1.52*k,1.52*k,"a4faff").CFrame=base*C(0,h,0)*A(0,0,.785)
 end
end
local function crag(f,x,z,w,d,top,kind)
 local bottom=-r(17,38)
 part("Cliff",f,x,(top+bottom)/2,z,w,top-bottom,d,"58688a")
 part("Root",f,x,bottom-5,z,w*.7,13,d*.7,"3f5073")
 for i=-1,1,2 do
  local h=r(8,20)
  part("Rock face",f,x+i*w*.28,top-h/2-1,z-d/2,w*.35,h,2.4,if i==1 then "7186aa" else "65789e")
  local len=r(4,13)
  part("Ivy",f,x+i*w*.31,top-len*.5,z-d/2-1.4,1.1,len,.7,"63aa23")
  part("Vine",f,x-i*w*.3,top-len*.5,z+d/2,.85,len,1,"79c639")
 end
 part("Grass",f,x,top,z,w+.6,2,d+.7,"86ce32").TopSurface=Enum.SurfaceType.Studs
 if kind==1 then tree(f,x,top+1,z,r(.74,1.1))
 elseif kind==2 then crystal(f,x,top+1,z,.83) end
 for i=1,3 do
  local X=x+r(-.36,.36)*w
  part("Flower",f,X,top+1.4,z-d*.33,1.1,1.1,1.1,if i==1 then "fff4ad" else "ff8ada")
 end
end

-- Overlap every tier even at the valleys. Keep high geometry outside the camera orbit.
for i=0,47 do
 local t=i*math.pi/24
 local f=origin*A(0,t,0)
 local swell=math.sin(t*5)*21+math.sin(t*9+.9)*12
 puff(f,0,-63,222,110,77,163,"d7e9ff")
 puff(f,0,-51,304,115,88,132,"edf6ff")
 puff(f,0,12,360,144,186,120,"c0dbf7")
 puff(f,0,116,379,150,181,145,"e2f2ff")
 puff(f,r(-17,17),184+swell,390,r(101,147),r(83,138),r(99,147),"f5fbff")
 puff(f,r(-14,14),92+swell,346,r(65,103),r(56,104),84,"d6ecff")
 puff(f,r(-16,16),29+swell*.42,331,r(66,100),r(52,96),72,"edfaff")
 if i%3==1 then
  local y=r(111,182)
  crag(f,0,336,38,39,y,1)
  crag(f,-22,322,24,25,y*.76,2)
  crag(f,21,328,28,31,y*.84,0)
  for j=-2,2 do puff(f,j*14,y*.5+r(-9,9),310,38,28,30,"f1fbff") end
 end
end
local count=#g:GetChildren()
if apply then
 g.Parent=hub
 game:GetService("ChangeHistoryService"):SetWaypoint("High plaza cloud horizon")
else g:Destroy() end
return count
