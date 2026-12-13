-- Run in Edit after 06. Set onlyId to build a single biome.
local apply=false
local onlyId=nil
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local source=workspace.Worlds.WhisperingForest
local guard=source.ForestBoundary
assert(#guard:GetChildren()==96)
local styles={
 -- stone, shadow, light, cap, mist, amplitude
 [2]={"607ea3","394e77","a0cae9","f4fcff","e4f7ff",153},
 [3]={"b95024","7e3830","e47831","ffbb5a","ffd898",96},
 [4]={"413849","231f30","645469","764138","837887",119},
 [5]={"186b92","194470","269db1","4cead4","96f5fb",82},
 [6]={"534369","30294d","766496","73bd45","cdadff",105},
}
local report={}
for id=2,6 do
 if onlyId and onlyId~=id then continue end
 local m=workspace.Worlds["Biome"..id]
 assert(m:GetAttribute("WorldId")==id and m.SkyCliffs and not m:FindFirstChild("BiomeBoundary") and not m:FindFirstChild("Skyline"))
 local f=m:GetPivot()
 local region=m.HuntingBounds
 assert((region.Position-f:PointToWorldSpace(Vector3.new(0,0,80))).Magnitude<.1 and region.Size.Z==768)
 assert((f:PointToObjectSpace(m.ReturnGate.Position)-Vector3.new(0,3.5,-257.75)).Magnitude<.1)
 local wall=guard:Clone()
 wall.Name="BiomeBoundary"
 wall:PivotTo(f*source:GetPivot():ToObjectSpace(guard:GetPivot()))
 local c=styles[id]
 local g=Instance.new("Model")
 g.Name="Skyline" g.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 local V,C=Vector3.new,CFrame.new
 local rng=Random.new(7381*id)
 local function r(a,b) return rng:NextNumber(a,b) end
 local function make(cf,name,x,y,z,w,h,d,col,mode)
  local p=Instance.new("Part")
  p.Name=name p.Size=V(w,h,d)
  p.Anchored=true p.CanCollide=mode=="rock" p.CanQuery=p.CanCollide p.CanTouch=false
  p.CFrame=cf*C(x,y+h/2,z)
  local tint=r(-.11,.09)
  p.Color=Color3.fromHex(col):Lerp(Color3.fromHex(if tint>0 then "ddf8ff" else "1c1835"),math.abs(tint))
  p.Material=if mode=="glow" then Enum.Material.Neon else Enum.Material.SmoothPlastic
  if mode=="glow" then p.CastShadow=false end
  if name=="Crown" then p.TopSurface=Enum.SurfaceType.Studs end
  p.Parent=g
  return p
 end
 local function mist(cf,x,y,z,k,bubble)
  local p=make(cf,if bubble then "Bubble" else "Mist",x,y,z,86*k,(if bubble then 86 else 41)*k,(if bubble then 86 else 59)*k,c[5])
  local mesh=Instance.new("SpecialMesh") mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=p
  p.CastShadow=false p.Transparency=if bubble then .53 else .36
  if bubble then p.Material=Enum.Material.Glass end
 end
 local function frame(t)
  local v=V(math.sin(t),0,math.cos(t))
  return f*CFrame.fromMatrix(V(v.X*511,0,80+v.Z*426),V(v.Z,0,-v.X),V(0,1,0),v)
 end
 local function crown(cf,x,y,z,w,d)
  make(cf,"Crown",x,y-4,z,w+2,6,d+2,c[4],"rock")
  if id==2 or id==6 then
   for j=1,rng:NextInteger(1,3) do
    local h=r(6,28)
    make(cf,if id==2 then "Icicle" else "Trailing moss",x+r(-.4,.4)*w,y-h,z-d/2-1,r(2,5),h,3,if id==2 then "9adfff" else "529628")
   end
  elseif id==3 then
   make(cf,"Sandstone band",x,y-11,z,w+.6,4,d+.6,c[3])
  end
 end
 local function landmark(cf,y,k)
  local function b(n,x,a,z,w,h,d,col,mode)
   return make(cf,n,x*k,y+a*k,z*k,w*k,h*k,d*k,col,mode)
  end
  if id==2 then
   b("Fir",0,0,0,5,25,5,"684435")
   for j=0,3 do
    local w=33-j*8
    b("Fir needles",0,9+j*9,0,w,8,w,"176069")
    b("Snow",0,15+j*9,0,w-2,5,w-2,c[4])
   end
  elseif id==3 then
   b("Saguaro",0,0,0,7,32,7,"388e38")
   for _,s in {-1,1} do
    b("Arm",6*s,11+s*3,0,10,5,5,"409a41")
    b("Tip",10*s,12+s*3,0,5,11,5,"64b23c")
   end
  elseif id==4 then
   for j=-1,1 do
    local h=if j==0 then 31 else r(9,23)
    b("Obsidian",j*8,0,0,8,h,9,"312435")
    b("Ember",j*8,h,0,6,3,6,"ff6222","glow")
   end
  elseif id==5 then
   local col=({"ff489a","ffae21","ab56eb","45e988"})[rng:NextInteger(1,4)]
   for j=-2,2 do
    local h=r(12,38)
    b("Coral",j*6,0,j%2*4,6,h,6,col)
    b("Polyp",j*6,h,j%2*4,6.4,2,6.4,"fff2bc")
   end
   for j=1,5 do mist(cf,r(-12,12),y+40*k+j*11,-10,r(.04,.11),true) end
  else
   b("Stalk",0,0,0,12,33,12,"f1bc94")
   b("Gills",0,31,0,43,3,43,"ff90cf","glow")
   b("Mushroom",0,34,0,48,8,48,"8d3eca")
   b("Mushroom",0,42,0,35,7,35,"b65fee")
   b("Mushroom",0,49,0,20,5,20,"da71f9")
   for j=1,4 do local a=j*math.pi*.5 b("Spot",14*math.sin(a),49,14*math.cos(a),6,1,6,"ffe9ff") end
  end
 end
 local function fall(cf,y,side)
  local z=side*56
  local bottom=if side==1 then -144 else 0
  local hot=id==4
  make(cf,"Shelf",0,y-8,z,31,8,25,c[1],"rock")
  make(cf,"Source",0,y,z,21,1.2,28,if hot then "ff7e13" else "23caff",if hot then "glow" else nil)
  for j=-3,3 do
   local p=make(cf,"Falls",j*3,bottom,side*69,3.1,y-bottom+1,3,if hot then (if j%2==0 then "ff480f" else "ffac26") else (if j%2==0 then "54cfff" else "b4faff"),if hot then "glow" else nil)
   p.Transparency=if hot then .08 else .18
  end
  for j=1,5 do mist(cf,j*6-18,bottom-2,side*69,r(.1,.26)) end
 end
 for i=0,71 do
  local t=i*math.pi/36
  local cf=frame(t)
  local back=(1+math.cos(t))*.5
  local wave=.49*math.cos(t*5+id)+.3*math.sin(t*9+id*.4)+.21*math.cos(t*13)
  local h=math.max(44,57+back*c[6]+(32+back*62)*wave+r(-12,10))
  if id==3 and (i<=2 or i>=70) then h=66 end
  if id==4 and (i<=3 or i>=69) then h=258-math.min(i,72-i)*42 end
  local d=r(84,100)
  make(cf,"Rim",0,-58,0,62,h+58,d,c[1],"rock")
  crown(cf,0,h,0,62,d)
  make(cf,"Root",0,-r(95,116),-18,57,68,65,c[2])
  local spring=(id~=3 and (i==33 or i==40 or i==8 or i==56 or (id==4 and (i==0 or i==1 or i==71))))
  local arch=id==3 and (i<=2 or i>=70)
  if spring then fall(cf,h-2,if i==33 or i==40 then 1 else -1) end
  if not arch and not spring and i%2==0 then
   local n=if id==2 then 4 elseif id==3 then 2 else 3
   local rise=r(.17,.56)*h
   for j=1,n do
    local w=77-j*(if id==2 then 14 else 8)
    make(cf,"Summit",0,h+(j-1)*rise/n,8,w,rise/n+1,w,c[3],"rock")
    if j==n then crown(cf,0,h+rise,8,w,w) end
   end
   if i%4==0 then landmark(cf,h+rise+1,r(.65,1.26)) end
  end
  if not spring then
   local w=r(22,52)
   local high=r(.34,.87)*h
   local base=-r(42,92)
   make(cf,"Outer ribs",0,base,47,w,high-base,42,c[3],"rock")
   crown(cf,0,high,47,w,42)
   make(cf,"Spur",0,base-29,37,w*.78,41,35,c[2])
   if math.abs(i-36)>2 then
    local z=-r(43,59)
    local y=r(.3,.73)*h
    make(cf,"Inner ridge",0,-6,z,w,y+6,30,c[3],"rock")
    crown(cf,0,y,z,w,30)
    if i%3==1 then landmark(cf,y+1,r(.66,1.24)) end
   end
  end
  if i%5==2 and not arch then
   for j=-2,2 do mist(cf,j*25,h*.55+r(-16,12),-60,r(.58,1.1)) end
  end
  if i%8==1 then for j=-2,2 do mist(cf,j*22,r(-106,-78),60,r(.58,1.13)) end end
 end
 if id==3 then
  local cf=frame(0)
  for _,s in {-1,1} do
   for j=0,4 do
    make(cf,"Arch pier",s*(103-j*j*3),62+j*24,0,58,25,62,if j%2==0 then c[1] else c[3],"rock")
   end
  end
  make(cf,"Keystone",0,171,0,83,28,62,c[3],"rock")
  crown(cf,0,199,0,83,62)
 elseif id==4 then
  for i=1,14 do mist(frame(0),r(-23,23)+i*5,248+i*9,6,r(.6,1.45)) end
 end
 table.insert(report,m.Name.." "..#g:GetChildren())
 if apply then
  region:SetAttribute("PreGuardWidths",region:GetAttribute("ShoreWidths"))
  region:SetAttribute("ShoreWidths",source.HuntingBounds:GetAttribute("ShoreWidths"))
  wall.Parent=m
  g.Parent=m
 else
  wall:Destroy() g:Destroy()
 end
end
if apply then game:GetService("ChangeHistoryService"):SetWaypoint("Biome skylines and cliff guards") end
return table.concat(report,", ")
