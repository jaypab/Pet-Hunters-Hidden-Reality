-- Sky Harbor perimeter. Run once in Edit with apply=true.
local apply=false
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local hub=workspace.SkyHarbor
assert(not hub:FindFirstChild("Sanctuary") and not hub:FindFirstChild("PlazaBoundary"))
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local origin=C(3650,779,1190)
local rng=Random.new(3912)
local function r(a,b) return rng:NextNumber(a,b) end
local function model(name,mode)
 local m=Instance.new("Model") m.Name=name m.ModelStreamingMode=mode return m
end
local wall=model("PlazaBoundary",Enum.ModelStreamingMode.Persistent)
local g=model("Sanctuary",Enum.ModelStreamingMode.Atomic)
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
for i=0,5 do
 local f=origin*A(0,i*math.pi/3+math.pi/2,0)
 local p=Instance.new("Part")
 p.Name="Edge guard" p.Anchored=true p.Transparency=1 p.CastShadow=false
 p.Size=V(162,600,2) p.CFrame=f*C(0,220,137)
 p.CanTouch=false p.CanCollide=true p.Parent=wall
 for j=-5,5 do
  local x=j*17
  local high=12+6*math.cos(j*1.6+i)+r(0,5)
  puff(f,x,6,164,36,36,33,"e4f3ff")
  puff(f,x+r(-6,6),high,171,r(27,38),r(19,33),33,"f7fcff")
  puff(f,x+r(-4,4),r(1,5),153,r(17,25),r(12,22),20,"f4faff")
 end
 for j=-1,1,2 do
  local x=j*(if j==1 then 48 else 36)
  local y=r(29,42)
  crag(f,x,162,18,19,y,if j==1 then 1 else 2)
  crag(f,x+j*12,157,11,14,y*.72,if j==1 then 2 else 1)
  crag(f,x-j*13,154,12,13,y*.53,0)
 end
 if i%2==0 then
  crag(f,0,177,20,18,16,0)
  part("Pool",f,0,17.14,179,11,.4,16,"27dfff")
  for j=-3,3 do
   local h=r(62,70)
   local p=part("Waterfall",f,j*1.5,17-h/2,187,1.52,h,1.7,({"1cbff5","6de8ff","2acefc","32cffa","89f6ff","28c3fb","4fdfff"})[j+4])
   p.CastShadow=false p.Transparency=.13
  end
  for j=-2,2 do puff(f,j*3,-47+r(-2,2),187,7,5,7,"edffff") end
 end
end
local count=#g:GetDescendants()
if apply then
 wall.Parent=hub g.Parent=hub
 game:GetService("ChangeHistoryService"):SetWaypoint("Sky Harbor sanctuary")
else wall:Destroy() g:Destroy() end
return count
