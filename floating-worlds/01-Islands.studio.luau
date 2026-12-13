local apply=false
local function build()
-- Edit-mode migration. Build a detached copy before archiving any original geometry.
local w=workspace
local V,B,A=Vector3.new,CFrame.new,CFrame.Angles
local O=V(3650,779,1190)
local ss=game.ServerStorage
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
assert(not w:FindFirstChild("SkyHarbor"))
local source=w["07 Expanded Plaza and Island Joins"]
local edge=source["Biome edge terrain"]
local function group(parent,name,class)
 local m=Instance.new(class or "Folder") m.Name=name m.Parent=parent return m
end
local old=group(nil,"BeforeFloatingIslands_"..os.time())
local islands=group(nil,"Worlds")
local hub=group(nil,"SkyHarbor")
local clouds=group(hub,"Cloudbanks")
local random=Random.new(685)
local function block(m,n,cf,size,color,solid)
 local p=Instance.new("Part")
 p.Anchored=true p.Name=n p.Size=size p.CFrame=cf p.Color=Color3.fromHex(color)
 p.CanCollide=solid==true p.CanQuery=p.CanCollide p.CanTouch=false p.CastShadow=solid==true
 p.Parent=m return p
end
local function cloud(m,cf,k)
 for i=1,5 do
  local off=(i-3)*.55
  local h=(1.5-math.abs(off)*.65)*k
  local p=block(m,"Mist",cf*B(off*k,random:NextNumber(-.13,.13)*k,random:NextNumber(-.23,.23)*k),V(k*1.5,h,k*1.4),if i%2==0 then "edf6ff" else "ffffff")
  local mesh=Instance.new("SpecialMesh") mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=p
  p.Transparency=.08
 end
end
local function copy(v,parent)
 local c=assert(v:Clone(),v.Name) c.Parent=parent return c
end
local paving=copy(source["Plaza paving"],hub)
local hex=group(hub,"Island foundation")
for _,p in paving:GetChildren() do
 if p.Name=="Plaza foundation" then
  for i,scale in {1,.94,.81,.65} do
   local a=copy(p,hex) a.Name="Basalt tier"
   a.Size=V(12,p.Size.Y*scale,p.Size.Z*scale)
   a.CFrame=B(O+(p.Position-O)*scale-V(0,6+11*(i-1),0))*p.CFrame.Rotation
   a.Color=Color3.fromHex(({"747e9c","525f80","404a6a","343c58"})[i])
  end
 end
end
for i=0,5 do
 local f=B(O)*A(0,i*math.pi/3+math.pi/2,0)
 for j=-6,6 do
  local x=12*j
  local height=random:NextNumber(13,31)
  block(hex,"Cliff",f*B(x,-height/2,136.5),V(12.2,height,4),"536081",true)
  block(hex,"Coping",f*B(x,.47,136),V(12.06,1.2,3.6),"b6c3dd",true)
  if j%2==0 then
   block(hex,"Post",f*B(x,1.9,136),V(2.7,3.4,2.7),"8092b2",true)
   block(hex,"Cap",f*B(x,3.7,136),V(3,.45,3),"f5cb62",true)
   if j<6 then block(hex,"Rail",f*B(x+12,2.45,136),V(23,.68,.74),"798ab2",true) end
  end
 end
 for j=-2,2 do cloud(clouds,f*B(j*34,random:NextNumber(-18,-9),random:NextNumber(157,171)),random:NextNumber(15,22)) end
end
for i=1,36 do cloud(clouds,B(O)*A(0,i*2.4,0)*B(0,-random:NextNumber(48,108),random:NextNumber(225,501)),random:NextNumber(17,40)) end
local config=require(game.ReplicatedStorage.PetHunters.Config.WorldConfig)
local archive={w.Worlds,w["01 Floating Hexagonal Hull"],w["02 Perimeter Masonry"],w["03 Radial Walls"],source,w.Portals.BiomePortals}
local inland={}
local function closest(pos)
 local best,score=1,-math.huge
 for i,d in inland do local a=d:Dot(pos-O) if a>score then best=i score=a end end
 return best
end
local frames={}
local t={}
for id=1,6 do
 local spec=config[id]
 local name=spec.Name
 local key=(9+id).." "..name
 local gate=w.Portals.BiomePortals[key]
 local dir=((gate.Portal.Position-O)*V(1,0,1)).Unit
 inland[id]=dir
 local frame=CFrame.lookAt(O,O-dir)
 frames[id]=frame
 local model=group(islands,spec.InstanceName,"Model")
 model:SetAttribute("WorldId",id)
 model:SetAttribute("Title",name)
 local terrain=group(model,"Scenery")
 local origin=if id==1 then w.Worlds.WhisperingForest else w
 local main=origin[key]
 local far=origin[(19+id).." "..name..(if id==5 then " Landmarks" else " Frontier")]
 if id~=1 then table.insert(archive,main) table.insert(archive,far) end
 local scene=copy(main,terrain)
 copy(far,terrain)
 for _,p in scene:GetChildren() do
  if p:IsA("BasePart") and (p.Position-O):Dot(dir)<125 and (p.Name=="Biomes surface" or p.Name=="Ocean entry quay" or p.Name=="Biomarked plaza inlay") then
   p.Parent=paving
  end
 end
 if id==1 then
  for _,p in origin:GetChildren() do
   if p~=main and p~=far and p.Name~="SkyboundWorldBounds" and p.Name~="Arrival" then copy(p,terrain) end
  end
 end
 copy(edge[name],terrain)
 copy(edge["Matched terrain"][name],terrain)
 copy(source["Biome front walls"][name.." entrance wall"],terrain)
 local fx=copy(gate,model) fx.Name="PortalFX"
 local function marker(n,z,y)
  local p=block(model,n,frame*B(0,y,z),V(1,1,1),"ffffff") p.Transparency=1 return p
 end
 local bounds=marker("HuntingBounds",395,0)
 bounds.Size=V(768,200,526)
 bounds:SetAttribute("HalfWidthSlope",1/math.sqrt(3))
 bounds:SetAttribute("WidthAtCenter",395/math.sqrt(3))
 local arrival=marker("Arrival",157,.8)
 arrival.CFrame*=A(0,math.pi,0)
 local portal=marker("ReturnGate",137.25,3.5)
 local prompt=group(portal,"ReturnToPlaza","ProximityPrompt")
 prompt.ObjectText=name prompt.ActionText="Return to plaza" prompt.RequiresLineOfSight=false prompt.MaxActivationDistance=13
 local floor=group(model,"FloatingFoundation")
 local top=({"58994b","d6eaff","e3aa60","674344","37adc1","768953"})[id]
 for row=0,43 do
  local z=125+row*12
  local width=2*((z+6)/math.sqrt(3)+2)
  block(floor,"Bedrock",frame*B(0,-10.7,z),V(width,20,12.08),"5a6381",true)
  block(floor,"Ground",frame*B(0,-.52,z),V(width,.92,12.02),top,true)
  block(floor,"Low shelf",frame*B(0,-27,z),V(width*.9,15,12.04),"444b67")
  if row>4 and row<41 then block(floor,"Keel",frame*B(0,-41,z),V(width*.68,17,12.04),"333954") end
  for _,s in {-1,1} do
   local h=random:NextNumber(23,53)
   block(floor,"Crag",frame*B(s*(width/2-4),-h/2-.15,z),V(10,h,12.4),if row%2==0 then "596484" else "485777")
  end
 end
 for _,s in {-1,1} do
  local side=frame*A(0,s*math.pi/6,0)
  for j=0,24 do
   local z=151+j*24
   block(floor,"Boundary",side*B(s*1.2,1.27,z),V(3.6,3.85,24.1),"657392",true)
   block(floor,"Lip",side*B(s*1.2,3.28,z),V(4.13,.6,24.15),"a0afc4",true)
   if j%6==0 then cloud(floor,side*B(24*s,-19,z),random:NextNumber(18,33)) end
  end
 end
 for j=-3,3 do
  block(floor,"Landing cliffs",frame*B(j*21,-15,122),V(21.15,29.9,8),"687693",true)
  if j%2==0 then cloud(floor,frame*B(22*j,-16,108),19) end
 end
end
for _,g in {w["02 Perimeter Masonry"],edge["Edge accents"]} do
 for _,o in g:GetChildren() do
  local pos=if o:IsA("BasePart") then o.Position elseif o:IsA("Model") then o:GetBoundingBox().Position else nil
  if pos then copy(o,islands[config[closest(pos)].InstanceName].Scenery) end
 end
end
for id,from in frames do
 local model=islands[config[id].InstanceName]
 local angle=math.rad(-135+45*(id-1))
 local d=V(math.cos(angle),0,math.sin(angle))
 local pos=O+d*({708,799,733,749,788,716})[id]+V(0,({0,39,-15,20,-31,6})[id],0)
 local target=CFrame.lookAt(pos,pos-d)
 model.WorldPivot=from*B(0,0,137.25)
 model:PivotTo(target)
 model.WorldPivot=model.HuntingBounds.CFrame
 assert((model.ReturnGate.Position-pos).Magnitude<5)
 table.insert(t,model.Name.." "..tostring(model.Arrival.Position:Floor()).." parts "..#model:GetDescendants())
end
if not apply then islands:Destroy() hub:Destroy() return table.concat(t,"\n") end
old.Parent=ss
for _,o in archive do o.Parent=old end
islands.Parent=w hub.Parent=w
game:GetService("ChangeHistoryService"):SetWaypoint("Separate six Pet Hunters sky islands")
return old.Name.."\n"..table.concat(t,"\n")
end
local report=build()
if not apply then return report end
print(report)
local backup=game.ServerStorage[report:split("\n")[1]]
local loose=Instance.new("Folder") loose.Name="LooseScenery" loose.Parent=backup
local o=Vector3.new(3650,779,1190)
local count=0
for _,m in workspace:GetChildren() do
 if m:IsA("Model") and ({Crystal=true,streamLayer=true,Jet=true,["stair house thai"]=true,CircleFall=true})[m.Name] then
  local at=m:GetBoundingBox().Position
  local nearest,score=nil,-math.huge
  for _,g in backup.BiomePortals:GetChildren() do
   local d=((g.Portal.Position-o)*Vector3.new(1,0,1)).Unit
   local v=(at-o):Dot(d)
   if v>score then score=v nearest=g end
  end
  local id=tonumber(nearest.Name:sub(1,2))-9
  local new=workspace.Worlds[if id==1 then "WhisperingForest" else "Biome"..id]
  local old=nearest.Portal.CFrame
  local clone=m:Clone()
  clone:PivotTo(new.PortalFX.Portal.CFrame*old:Inverse()*m:GetPivot())
  clone.Parent=new.Scenery m.Parent=loose count+=1
 end
end
game:GetService("ChangeHistoryService"):SetWaypoint("Move waterfalls and stairs with island scenery")
return count
