local apply=false
-- Pet Hunters: stepped island outlines, retaining every interior model in local space.
local w=workspace
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local V,B,A=Vector3.new,CFrame.new,CFrame.Angles
local palette={
 {"619b65","528759","7cbb66","514964","308453","79c342"},
 {"d7efff","a4d4ef","f7fcff","6481a4","23666b","31898b"},
 {"ebb169","d2894c","ffcb79","9b553c","bb5b32","ff9943"},
 {"494a5f","38394d","676079","30293d","b63618","ff7b19"},
 {"e6ab65","d49457","f8cc86","27627e","20b9b8","f56f9d"},
 {"28648b","1c5572","347b90","313956","676eb4","d894ff"},
}
local function group(parent,name)
 local g=Instance.new("Folder") g.Name=name g.Parent=parent return g
end
local backup=group(nil,"BeforeRoundIslands_"..os.time())
local plans={}

local report={}
local function piece(g,name,f,x,y,z,sx,sy,sz,c,solid,glow)
 local p=Instance.new("Part")
 p.Name=name p.Anchored=true p.CanCollide=solid==true p.CanQuery=p.CanCollide p.CanTouch=false
 p.Size=V(sx,sy,sz) p.CFrame=f*B(x,y,z)
 p.Color=Color3.fromHex(c) p.Material=if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
 p.CastShadow=not glow p.Parent=g return p
end
for _,m in w.Worlds:GetChildren() do
 local id=m:GetAttribute("WorldId")
 if not palette[id] then continue end
 assert(not m:FindFirstChild("RoundedTerrain"),"Already applied")
 local g=group(nil,"RoundedTerrain")
 local cliff=group(g,"Cliffs")
 local ground=group(g,"Hunting meadows")
 local details=group(g,"Landmarks")
 local f=m.HuntingBounds.CFrame
 local c=palette[id]
 local rng=Random.new(5129+id*31)
 local function r(a,b) return rng:NextNumber(a,b) end
 local function box(parent,n,x,y,z,sx,sy,sz,color,solid,glow)
  return piece(parent,n,f,x,y,z,sx,sy,sz,color,solid,glow)
 end
 local function slab(x,z,y,sx,h,sz,color)
  local p=box(details,"Terrace",x,y+h/2,z,sx,h,sz,color,true)
  p.TopSurface=Enum.SurfaceType.Studs
 end
 local function tree(x,z,y,k)
  slab(x,z,y,2.8*k,9*k,2.8*k,"70432e")
  for i=0,2 do
   local size=(if id==2 then 14-4*i else 15-3*i)*k
   slab(x,z,y+(6+3.8*i)*k,size,4.1*k,size,if i==2 and id==2 then c[3] elseif i==1 then c[6] else c[5])
  end
 end
 local function feature(x,z,y,k)
  if id==1 or id==2 then tree(x,z,y,k)
  elseif id==3 then
   if r(0,1)<.54 then
    slab(x,z,y,2.6*k,13*k,2.6*k,"40864b")
    for _,s in {-1,1} do
     slab(x+2.3*k*s,z,y+(5+s)*k,4.4*k,2*k,2*k,"499a54")
     slab(x+4*k*s,z,y+(6+s)*k,2*k,4*k,2*k,"4fa256")
    end
   else
    for i=0,3 do local a=(18-3*i)*k slab(x,z,y+i*5*k,a,5*k,a*.81,if i==3 then c[6] else c[5]) end
   end
  elseif id==4 then
   for i=0,2 do slab(x,z,y+i*5*k,(15-i*4)*k,5*k,(16-i*4)*k,c[4]) end
   box(details,"Ember",x,y+15*k,z,5*k,.48,5*k,c[6],false,true)
   box(details,"Lava vein",x+6*k,y+.1,z,15*k,.22,2*k,c[6],false,true)
  elseif id==5 then
   local hue=({"ff6981","57c8ca","ae67d4","ff9859"})[rng:NextInteger(1,4)]
   for i=-1,1 do
    local h=r(5,13)*k
    slab(x+i*3*k,z,y,2.4*k,h,2.7*k,hue)
    slab(x+i*3*k,z,y+h,3.1*k,k,3*k,"ffd7a1")
   end
  else
   slab(x,z,y,4*k,10*k,4*k,"c4b2d7")
   slab(x,z,y+9*k,15*k,3*k,15*k,c[5])
   slab(x,z,y+12*k,11*k,3*k,11*k,c[6])
   for i=-1,1 do box(details,"Spore",x+i*3*k,y+15*k,z+i*i*k,1.6*k,.4,1.6*k,"fff0be",false,true) end
  end
 end
 local widths={}
 local radius=(m.ReturnGate.Position*V(1,0,1)-V(3650,0,1190)).Magnitude+257.75
 local function width(z,s)
  local u=math.abs((z-48)/384)
  local round=419*(math.max(0,1-u^3.05))^(1/3.05)
  local rough=math.sin(z/42+id+s)*7+math.cos(z/17+s)*4
  local edge=math.min(round+rough,(radius+z-8)*.41421356-38)
  if z>=-282 and z<=275 then edge=math.max(edge,(z+403)*.57736+10) end
  return 4*math.floor(edge/4)
 end
 local function floor(x,z,sx,sz,y)
  if sx<1 then return end
  local p=box(ground,"Island turf",x,y-.55,z,sx,1.1,sz,c[1],true)
  p.Material=Enum.Material.Plastic
  if sx>14 then p:SetAttribute("SpawnFloor",true) end
 end
 for i=0,47 do
  local z=-328+i*16
  local left,right=width(z,-1),width(z,1)
  widths[i+1]={left,right}
  local mid=(right-left)/2
  local span=left+right
  assert(span>80)
  local margin=(radius+z-8)*.41421356-math.max(left,right)
  assert(margin>=26,"island spacing")

  box(cliff,"Bedrock",mid,-10.4,z,span,19.1,16.02,"59607b",true)
  box(cliff,"Middle strata",mid,-28,z,span*.94,18,16.01,c[4])
  box(cliff,"Deep strata",mid,-47,z,span*.84,22,16.01,"38425e")
  if i>4 and i<43 then box(cliff,"Keel",mid,-64,z,span*.68,r(17,29),16.05,"30394e") end
  local inner=if z < -280 or z>272 then 0 else (z+403)*.57736+3
  if inner>0 then
   box(cliff,"Subsoil",0,-.62,z,inner*2,1.08,16,c[1],true).Material=Enum.Material.Plastic
  end
  for _,s in {-1,1} do
   local edge=if s==1 then right else left
   local available=edge-inner
   floor(s*(edge+inner)/2,z,available,16,-.07)
   local h=r(23,52)
   box(cliff,"Fracture",s*(edge-7),-h*.5-.95,z,17,h,15.96,if i%3==0 then "69768e" else c[4],true)
   box(cliff,"Rim",s*(edge-5),-.04,z,10,1.6,15.98,c[2],true)
   if available>53 and r(0,1)<.52 then
    local x=s*(edge-r(18,math.min(available-19,49)))
    local height=r(1,15)
    slab(x,z,-.1,r(21,35),height,r(16,30),c[2])
    slab(x,z,height-.1,21,1.5,19,c[3])
    if r(0,1)<.78 then feature(x,z,height+1.4,r(.6,1.94)) end
   end
   if i%6==2 then
    local x=s*(edge+10)
    for j=-1,1 do
     local cloud=box(cliff,"Cloud",x,-24+r(-5,5),z+j*13,r(24,41),r(13,20),r(22,33),"f6faff")
     local mesh=Instance.new("SpecialMesh") mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=cloud
     cloud.Transparency=.1 cloud.CastShadow=false
    end
   end
  end
 end
 -- Broad, irregular groups of biome-specific scenery on the new ground.
 for _,side in {-1,1} do
  for i=1,10 do
   local z=-239+(i-1)*43+r(-9,9)
   local inner=(z+395)*.57736
   local edge=math.min(width(z-20,side),width(z+20,side))-49
   if edge-inner<69 then continue end
   local x=side*r(inner+26,edge-21)
   local h=r(.3,3.6)
   slab(x,z,-.1,r(32,49),h,r(28,43),c[2])
   slab(x,z,h-.1,31,1.3,27,if id==6 then "739750" else c[3])
   feature(x,z,h+1.2,r(1,1.55))
   if id~=4 and r(0,1)<.6 then feature(x+side*12,z+9,h+1.2,r(.55,.86)) end
   if i%3==1 then
    local color=({"47bae1","7ddaff","cb7645","ff6416","28c5ca","48bd86"})[id]
    box(details,"Pool",x,-.03,z+22,29,.12,9,color,false,id==4)
   end
  end
 end
 for _,z in {-304,308,357,396} do
  local widthHere=math.min(width(z-12,1),width(z+12,-1))-36
  for i=-4,4 do
   if i==0 and z<0 then continue end
   if r(0,1)<.27 then continue end
   local x=i*widthHere/4+r(-12,12)
   local zz=z+r(-11,11)
   local h=r(.45,9)
   slab(x,zz,-.1,r(24,39),h,r(19,31),c[2])
   slab(x,zz,h-.1,21,1.2,16,c[3])
   feature(x,zz,h+1.1,r(.69,2.1))
  end
 end
 -- Low patches carry the original tile palette past the old wedge.
 for _,side in {-1,1} do
  for j=1,95 do
   local z=r(-307,405)
   local inside=if z>=-272 and z<268 then (z+395)*.57736 else 0
   local limit=math.min(width(z-16,side),width(z+16,side))-23
   if limit<inside+17 then continue end
   local x=side*r(inside+8,limit)
   local tint=Color3.fromHex(c[1]):Lerp(Color3.fromHex(if j%2==0 then c[2] else c[3]),r(.12,.42))
   local p=box(details,"Ground patch",x,-.07+r(.01,.055),z,r(11,35),.14,r(9,22),tint:ToHex())
   p.Material=Enum.Material.Plastic
   if j%5==0 then
    for k=1,3 do
     slab(x+r(-6,6),z+r(-4,4),-.08,r(2,5),r(.5,3),r(2,6),if k==1 then c[3] else c[2])
    end
   end
  end
 end
 table.insert(report,m.Name.." "..#g:GetDescendants())
 table.insert(plans,{model=m,new=g,frame=f,widths=widths})
end
assert(#plans==6)
local scripts={} for _,root in {game.ServerScriptService,game.ServerStorage.PetHunters,game.ReplicatedStorage.PetHunters,game.StarterPlayer.StarterPlayerScripts} do for _,s in root:GetDescendants() do if s:IsA("LuaSourceContainer") then scripts[s.Name]=s end end end 
local edits={}
local function change(name,match,replacement)
 local obj=assert(scripts[name])
 local old=obj.Source
 local i,j=old:find(match,1,true)
 assert(i and not old:find(match,j+1,true),name)
 local src=old:sub(1,i-1)..replacement..old:sub(j+1)
 assert(loadstring(src))
 local copy=Instance.new("ModuleScript")
 copy.Name=name copy.Source=old copy.Parent=backup
 table.insert(edits,{obj,old,src})
end
change("ServerBootstrap","if not inBounds(arrival.Position,bounds)",[[local shore=region:GetAttribute("ShoreWidths")
        if shore then bounds.ShoreWidths=game:GetService("HttpService"):JSONDecode(shore) end
        if not inBounds(arrival.Position,bounds)]])
change("CaptureMath","return bounds ~= nil and position.X",[[if bounds and bounds.ShoreWidths then
        local rows=bounds.ShoreWidths
        local index=math.floor((position.Z-bounds.MinZ)*#rows/(bounds.MaxZ-bounds.MinZ))+1
        local width=rows[index]
        return width~=nil and position.X>=-width[1] and position.X<=width[2]
    end
    return bounds ~= nil and position.X]])
change("SnowyMountainWeather","local margin = math.min(depth, 514-depth, 53+0.57*depth-lateral, delta.Y+9, 160-delta.Y)",[[local margin = if player:GetAttribute("CurrentWorldId")==2 then math.min(delta.Y+9,160-delta.Y) else 0]])
if not apply then for _,plan in plans do plan.new:Destroy() end return table.concat(report,", ") end
backup.Parent=game.ServerStorage
for _,edit in edits do
 game:GetService("ScriptEditorService"):UpdateSourceAsync(edit[1],function(old)
  assert(old==edit[2])
  return edit[3]
 end)
end
for _,plan in plans do
 local m,f=plan.model,plan.frame
 local folder=group(backup,m.Name)
 m.FloatingFoundation.Parent=folder
 local old=m.HuntingBounds
 old:Clone().Parent=folder
 local exterior=group(folder,"Original rear wall")
 local waterfall=group(plan.new,"Falls")
 for _,p in m.Scenery:GetChildren() do
  if p:IsA("BasePart") and p.Name~="Guardian woodland footing" then
   if p.Name:match("^Cascade") then
    local clone=p:Clone()
    clone.CFrame+=f.ZVector*178
    clone.Parent=waterfall
   end
   p.Parent=exterior
  end
 end
 old:SetAttribute("HalfWidthSlope",nil)
 old:SetAttribute("WidthAtCenter",nil)
 old:SetAttribute("ShoreWidths",game:GetService("HttpService"):JSONEncode(plan.widths))
 old.Size=V(902,200,768)
 old.CFrame=f*B(0,0,48)
 plan.new.Parent=m
end
game:GetService("ChangeHistoryService"):SetWaypoint("Rounded floating island shores")
return backup.Name.." "..table.concat(report,", ")
