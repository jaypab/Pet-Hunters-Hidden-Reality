-- Replaces the outer cloud wall only. Set apply=true in Studio Edit mode.
local apply=false
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local hub=workspace.SkyHarbor
local old=hub.CloudHorizon
assert(hub.PlazaBoundary and hub.Sanctuary and not old:GetAttribute("Valley"))
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local origin=C(3650,779,1190)
local rng=Random.new(3927)
local function r(a,b) return rng:NextNumber(a,b) end
local g=Instance.new("Model")
g.Name="CloudHorizon"
g:SetAttribute("Valley",true)
g.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
local function frame(t) return origin*A(0,t,0) end
local function part(name,f,x,y,z,w,h,d,col)
 local p=Instance.new("Part")
 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
 p.Name=name p.Size=V(w,h,d) p.CFrame=f*C(x,y,z)
 p.Color=Color3.fromHex(col) p.Material=Enum.Material.SmoothPlastic
 p.Parent=g return p
end
local function tint(col,v)
 return Color3.fromHex(col):Lerp(Color3.fromHex(if v<0 then "172857" else "dcf6ff"),math.abs(v)):ToHex()
end
local function mist(f,x,y,z,w,h,d,col,alpha)
 local p=part("Mist",f,x,y,z,w,h,d,col)
 local mesh=Instance.new("SpecialMesh") mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=p
 p.Transparency=alpha
end
local function tree(f,x,y,z,k)
 local root=f*C(x,y,z)
 part("Trunk",root,0,6*k,0,3*k,13*k,3*k,"77452d")
 for j=-1,1,2 do
  local p=part("Branch",root,4*j*k,10*k,0,2*k,10*k,2*k,"77452d")
  p.CFrame*=A(0,0,-j*.91)
 end
 for i,a in {{-7,15,0,11},{7,16,0,12},{0,16,5,11},{1,21,-2,13}} do
  part("Leaves",root,a[1]*k,a[2]*k,a[3]*k,a[4]*k,7*k,10*k,({"4ca12e","6ac332","408e37","90d832"})[i]).TopSurface=Enum.SurfaceType.Studs
 end
end
local function ledge(f,x,y,z,w,d,plant)
 local grass=tint("79c734",r(-.13,.14))
 part("Grass shelf",f,x,y,z,w+1,3,d+1,grass).TopSurface=Enum.SurfaceType.Studs
 for j=1,3 do
  local h=r(6,math.min(34,w*.75))
  local a=x+r(-.44,.44)*w
  part("Ivy",f,a,y-h/2,z+d/2+1,r(1,3),h,1.4,tint("75b831",r(-.18,.12)))
  part("Blossom",f,a,y+2.3,z+d*.36,2.4,2,2.5,if j==1 then "ffd993" else "ff89ca")
 end
 if plant then tree(f,x,y+1,z,r(.72,1.42)) end
end
-- A continuous distant mountain silhouette, with broad valleys and offset peaks.
local function profile(t,heights)
 local index=(t/(2*math.pi)%1)*#heights
 local i=math.floor(index)
 local u=index-i
 return heights[i+1]*(1-u)+heights[(i+1)%#heights+1]*u
end
local far={322,404,274,267,382,241,305,247,350,381,270,230,330,281,389,278,241,305,353,252,306,365,258,275}
local middle={132,167,254,175,127,205,250,160,189,271,174,139,178,229,261,148,133,228,214,133,181,212,155,147}
for i=0,143 do
 local t=i*math.pi/72
 local f=frame(t)
 local h=profile(t,far)*.78+r(-12,13)
 local z=-709+r(-21,21)
 part("Blue range",f,0,(h-89)/2,z,52,h+89,98,tint("4b81b1",r(-.16,.08)))
 local y=profile(t,middle)*.69+r(-12,12)
 local depth=-531+r(-17,17)
 part("Foothills",f,0,(y-89)/2,depth,37,y+89,81,tint("759abb",r(-.23,.07)))
 if i%3==0 then
  mist(f,0,-64,-238,124,85,190,"d8edfc",0)
  mist(f,0,-57,-386,162,92,195,"d7efff",0)
 end
 if i%13==1 then
  local level=math.min(y+56,h-32)
  for j=-2,2 do mist(f,j*30,level+r(-12,10),-589,95,r(19,37),76,"dceffa",.57) end
 end
end
-- Sloping shoulders with inset summits on both distant layers.
for i=0,22 do
 local t=i*2*math.pi/23+r(-.06,.06)
 local f=frame(t)
 local high=profile(t,far)*.82+r(28,94)
 for j=-2,2 do
  local y=high-math.abs(j)*r(28,46)
  local p=part("Spur",f,j*36,y-93,-659+math.abs(j)*12,62,179,73,tint("77a0c6",r(-.08,.17)))
  p.CFrame*=A(0,0,j*.09)
  part("Peak",f,j*36,y+2,-669+math.abs(j)*12,41,25,43,p.Color:ToHex())
 end
 local m=profile(t,middle)*.7
 for j=1,3 do
  local w=139-j*30
  part("Steps",f,0,m-58+j*28,-476-j*12,w,42,w,tint("76a2c3",r(-.1,.13)))
 end
end
-- Foreground cliffs have deliberate gaps for the waterfall and natural arch.
local rim={28,54,130,168,114,69,51,85,146,130,92,56,37,70,123,171,81,41,61,120,153,93,51,36}
local function cliff(f,x,z,w,d,h,plant)
 part("Slate",f,x,(h-57)/2,z,w,h+57,d,tint("53698c",r(-.13,.16)))
 for j=-1,1 do
  local cap=h-r(3,16)
  part("Fracture",f,x+j*w*.31,(cap-31)/2,z+d/2,w*.32,cap+31,r(4,12),tint("60799a",r(-.12,.1)))
 end
 ledge(f,x,h,z,w,d,plant)
end
for i=0,95 do
 local t=i*math.pi/48
 local f=frame(t)
 local h=profile(t,rim)+r(-10,10)
 local z=-375+r(-16,14)
 if i<6 or i>90 or (i>=11 and i<=81) then
  cliff(f,0,z,38,55,h,i%5==1)
  if h>65 and r(0,1)>.34 then cliff(f,6,-326,31,26,h*r(.35,.71),i%3==0) end
 end
 if i%11==2 then
  local y=r(14,41)
  for j=-2,2 do mist(f,j*22,y+r(-6,6),-314,r(50,78),r(11,22),34,"f1faff",.62) end
 end
end
-- A two-drop cascade on the left of the main portal view.
local function falls(t,scale)
 local f=frame(t)
 local h=scale*171
 for _,s in {-1,1} do
  cliff(f,s*52,-393,49,60,h+12*s,true)
  cliff(f,s*77,-354,39,52,h*.64,s==1)
  cliff(f,s*43,-337,32,32,h*.35,s==-1)
 end
 cliff(f,0,-408,66,61,h,false)
 cliff(f,5,-356,70,42,h*.49,false)
 local function drop(x,top,base,z,width,reach)
  part("Stream",f,x,top+2,z-reach/2,width,2,reach+2,"32cded")
  for j=-5,5 do
   local w=width/11
   local p=part("Water curtain",f,x+j*w,(top+base+3)/2,z,w+.1,top+3-base,2.4,tint("2cdafa",r(-.09,.24)))
   p.Transparency=.08
   local len=(top-base)*r(.2,.89)
   part("Glint",f,x+j*w,base+len/2,z+1.3,r(.22,.61),len,.35,"cbfbff").Material=Enum.Material.Neon
  end
  for j=-4,4 do mist(f,x+j*width*.14,base+r(1,4),z+2,12,r(5,12),12,"e5fcff",.14) end
 end
 drop(-3,h,h*.49+2,-365,31,55)
 drop(3,h*.49,-13,-325,39,52)
end
falls(math.pi/6,1)
-- A stepped stone span frames the blue ridges on the opposite side.
local f=frame(-math.pi/5)
for _,s in {-1,1} do
 cliff(f,102*s,-371,69,68,139+9*s,true)
 cliff(f,133*s,-337,49,48,66+15*s,s==1)
 cliff(f,82*s,-329,40,33,38,false)
 for j=0,4 do
  local x=s*(69-12*j)
  local y=20+math.sqrt(92^2-(x*1.26)^2)
  local top=134+6*math.cos(j/2)+6*s
  part("Arch",f,x,(y+top)/2,-369,18,top-y,40,tint("35486e",r(-.08,.09)))
  part("Sod",f,x,top,-369,19,3,42,"79c838")
 end
end
part("Keystone",f,0,120,-369,34,24,42,"61799e")
ledge(f,0,133,-369,36,42,false)
for j=-2,2 do mist(f,j*27,68+r(-4,4),-427,100,89,58,"c6e6fc",.08) end
tree(f,101,149,-365,1.82)
for i=0,15 do
 local t=i*math.pi/8+.11
 local f=frame(t)
 if i~=1 and i~=14 then
  local h=r(29,74)
  for j=-1,1 do
   cliff(f,j*26,-299-r(12,18),29,19,h-math.abs(j)*17,j==0)
  end
 end
end
for _,a in {{.25,45},{-.28,47},{.84,71},{-.934,51},{1.6,67},{-1.74,43},{3.41,65},{2.43,70}} do
 local cf=frame(a[1])
 for j=-2,2 do
  cliff(cf,j*22,-339-r(-9,5),27,23,a[2]+r(-20,16),j==1)
 end
end
local count=#g:GetChildren()
if not apply then g:Destroy() return count end
local backup=Instance.new("Folder")
backup.Name="BeforeValley_"..os.time()
backup.Parent=game.ServerStorage
old.Parent=backup
g.Parent=hub
game:GetService("ChangeHistoryService"):SetWaypoint("Sky Harbor mountain valley")
return backup.Name.." "..count
