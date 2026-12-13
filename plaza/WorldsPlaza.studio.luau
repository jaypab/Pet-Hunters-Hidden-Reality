-- One-time migration for the pre-plaza Pet Hunters place with both original asset models in Workspace.
local apply=false
local function build()
local w=workspace
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local server=game.ServerStorage
local oldF=w["04 Crystal Fountain Plaza"]
local D=w.UIverseTopDonators
local template=w.PortalFX
local L,T,P=w.Lobby:Clone(),w.TrainingStations:Clone(),w.Portals:Clone()
local C=L.PlazaCommerce
local V,B,A=Vector3.new,CFrame.new,CFrame.Angles
local col=Color3.fromHex
local pi=math.pi
local center=V(3650,779.34,1190)
local base=B(center)
local stone,light,dark,blue,gold=col("929fb9"),col("ced6e8"),col("394564"),col("19dfff"),col("ffb82a")
local function new(class,parent,name)
 local a=Instance.new(class) a.Name=name a.Parent=parent return a
end
local backup=new("Folder",nil,"PlazaOriginals_"..os.time())
local root=new("Model",L,"WorldsPlaza")
local function part(m,name,cf,size,color,solid,glow)
 local p=Instance.new("Part")
 p.Name=name p.Size=size p.CFrame=cf p.Color=color
 p.Anchored=true p.CanCollide=solid==true p.CanTouch=false p.CanQuery=p.CanCollide
 p.Material=if glow then Enum.Material.Neon else Enum.Material.SmoothPlastic
 p.CastShadow=not glow p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=m return p
end
local function disc(m,name,cf,d,h,c,solid,glow)
 local p=part(m,name,cf*A(0,0,pi/2),V(h,d,d),c,solid,glow)
 p.Shape=Enum.PartType.Cylinder return p
end
local function sign(face,label,side,color,scale)
 local gui=new("SurfaceGui",face,"Sign"..side.Name)
 gui.Face=side gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize gui.CanvasSize=Vector2.new(900,205)
 gui.LightInfluence=0 gui.MaxDistance=185
 local text=new("TextLabel",gui,"Title")
 text.BackgroundTransparency=1 text.AnchorPoint=Vector2.new(.5,.5) text.Position=UDim2.fromScale(.5,.5)
 text.Size=UDim2.fromScale(.94,scale or .86) text.Font=Enum.Font.FredokaOne text.TextScaled=true text.Text=label text.TextColor3=color or Color3.new(1,1,1)
 local stroke=new("UIStroke",text,"Outline") stroke.Thickness=6 stroke.Color=col("14203c")
end
local function plaque(m,cf,width,height,title,c,edge)
 part(m,"Trim",cf,V(width+.47,height+.46,.53),edge,true)
 local p=part(m,"Nameplate",cf,V(width,height,.68),c)
 for _,s in {Enum.NormalId.Front,Enum.NormalId.Back} do sign(p,title,s) end
end
local function floor(m,cf,r,y)
 disc(m,"Footing",cf*B(0,(y-.62)/2,0),2*r,y+.62,stone,true)
 disc(m,"Pavers",cf*B(0,y+.055,0),2*r-.7,.12,light,true)
end
floor(root,base,34,.14)
disc(root,"Perimeter glow",base*B(0,.272,0),63,.055,blue,false,true)
disc(root,"Walkway",base*B(0,.305,0),62.15,.075,stone,true)
floor(root,base,25,.57)
floor(root,base,21,.95)
disc(root,"Portal halo",base*B(0,1.075,0),38.6,.06,blue,false,true)
disc(root,"Threshold",base*B(0,1.112,0),37.5,.065,stone,true)
local arch=new("Model",root,"WorldsGate")
local cf=base*B(0,1.15,0)
for _,s in {-1,1} do
 local x=s*11.25
 part(arch,"Column",cf*B(x,6,0),V(4.1,12,4.5),stone,true)
 for _,z in {-1,1} do
  part(arch,"Inset",cf*B(x,6,z*2.29),V(2.85,9,.21),dark)
  part(arch,"Power",cf*B(x,6,z*2.43),V(1.93,8.8,.22),blue,false,true)
 end
 for _,y in {1,6,11} do part(arch,"Capital",cf*B(x,y,0),V(5,if y==6 then .84 else 1.96,5.5),light,true) end
end
for i=0,14 do
 local a=(i+.5)*pi/15
 local f=cf*B(0,11.8,0)*A(0,0,a)
 part(arch,"Arch stone",f*B(11.25,0,0),V(4.12,2.74,4.6),if i%2==0 then stone else light,true)
 for _,s in {-1,1} do part(arch,"Arc",f*B(9.48,0,2.34*s),V(.28,2.04,.16),blue,false,true) end
end
for _,s in {-1,1} do
 local p=part(arch,"Worlds",cf*B(0,22.45,2.62*s),V(17,4.1,.28),col("135ccc"))
 part(arch,"Rim",cf*B(0,22.45,2.43*s),V(17.6,4.6,.2),blue,false,true)
 sign(p,"WORLDS",if s==1 then Enum.NormalId.Back else Enum.NormalId.Front)
end
local terminal=P.WorldTerminal
terminal.CFrame=cf*B(0,3.4,0) terminal.Transparency=1 terminal.CanCollide=false terminal.CanQuery=false terminal.CanTouch=false
terminal.WorldTravelPrompt.MaxActivationDistance=12 terminal.WorldTravelPrompt.RequiresLineOfSight=false
terminal.WorldTravelPrompt.ObjectText="Worlds" terminal.WorldTravelPrompt.ActionText="Choose world"
terminal.WorldTravelPrompt.Enabled=true
for _,v in terminal:GetChildren() do if v:IsA("BillboardGui") then v:Destroy() end end
local function vortex(parent,name,frame,tint,scale)
 local m=template:Clone() m.Name=name
 local p=m.Portal
 p.Transparency=1 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
 p.CFrame=frame
 p.Attachment.CFrame=CFrame.identity
 local hue=tint:ToHSV()
 for _,e in p.Attachment:GetChildren() do
  if not e:IsA("ParticleEmitter") then continue end
  local k={}
  for _,v in e.Size.Keypoints do table.insert(k,NumberSequenceKeypoint.new(v.Time,v.Value*scale,v.Envelope*scale)) end
  e.Size=NumberSequence.new(k)
  local colors={}
  for _,v in e.Color.Keypoints do
   local _,sat,value=v.Value:ToHSV()
   table.insert(colors,ColorSequenceKeypoint.new(v.Time,Color3.fromHSV(hue,math.min(1,sat*1.52+.08),value)))
  end
  e.Color=ColorSequence.new(colors) e.Enabled=true
 end
 m.Parent=parent
end
vortex(arch,"PortalFX",cf*B(0,10,0),col("146cff"),1.94)
local function align(model,point,normal,target)
 local origin=CFrame.lookAt(point,point+normal)
 model:PivotTo(target*origin:Inverse()*model:GetPivot())
end
local function place(m,normal,target)
 local box,size=m:GetBoundingBox()
 align(m,box.Position-V(0,size.Y/2,0),normal,target)
end
local function pad(x,z)
 local at=center+V(x,0,z)
 local f=CFrame.lookAt(at,center)
 floor(root,f,12.7,.24)
 return f*B(0,.36,0)
end
local sell=C.PetSellStall
local upgrade=sell:Clone() upgrade.Name="UpgradeStall"
T.UpgradeStall:Destroy() L.EquipmentStall:Destroy() L.ShopSign:Destroy()
upgrade.ShopCounter:Destroy()
upgrade.Parent=T
for _,p in upgrade:GetDescendants() do
 if p:IsA("BasePart") and p.Color.R>.8 and p.Color.G<.25 then p.Color=col("ffbc14") end
end
for _,m in {sell,upgrade} do
 local isSell=m==sell
 local f=pad(if isSell then -37 else 37,-22)

 local original=m:GetPivot().ZVector
 for _,p in m:GetDescendants() do if p:IsA("BillboardGui") then p:Destroy() end end
 place(m,original,f)
 plaque(m,f*B(0,12.05,0),if isSell then 10 else 13,2.9,if isSell then "SELL" else "UPGRADES",if isSell then col("df2438") else col("e58908"),gold)
 if not isSell then
  L.EquipmentCounter.CFrame=f*B(0,3,-4.3)
  local prompt=L.EquipmentCounter.EquipmentShopPrompt
  prompt.ActionText="Browse upgrades" prompt.ObjectText="Upgrades" prompt.MaxActivationDistance=10 prompt.Enabled=true
  T.UpgradeCounter.CFrame=L.EquipmentCounter.CFrame
  T.UpgradeCounter.PlotUpgradeShopPrompt.Enabled=false
  T.TrainingPad.CFrame=f*B(0,.02,-7.5)
  T.TrainingPad.PowerTrainingPrompt.Enabled=false
  disc(root,"Training zone",f*B(0,.03,-7.5),7,.06,gold,false,true)
  disc(root,"Training surface",f*B(0,.069,-7.5),6.57,.05,dark)
  for _,x in {-1,1} do part(root,"Weight",f*B(x*1.47,.108,-7.5),V(.65,.06,2.28),gold) end
  part(root,"Bar",f*B(0,.107,-7.5),V(2.8,.055,.46),light)
 end
end
local money=C.TopMoneyLeaderboard
place(money,money.Leaderboard.CFrame.LookVector,pad(37,22))
local board=new("Model",C,"TopDonorsDisplay")
for _,v in D:GetChildren() do
 if v:IsA("BasePart") and v.Name~="DonatePoint" and v.Name~="DonateFXPoint" then
  local copy=v:Clone() copy:ClearAllChildren() copy.Anchored=true copy.Parent=board
 end
end
board:ScaleTo(.685)
place(board,board.Screen.CFrame.RightVector,pad(-37,22))
local screen=board.Screen
screen.Color=col("0c392f")
for _,side in {Enum.NormalId.Right,Enum.NormalId.Left} do
 local gui=new("SurfaceGui",screen,"Donors"..side.Name)
 gui.Face=side gui.LightInfluence=.05 gui.MaxDistance=180 gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize gui.CanvasSize=Vector2.new(660,746)
 local function line(name,y,h,txt,color,bg)
  local a=new("TextLabel",gui,name) a.Size=UDim2.fromScale(.94,h) a.Position=UDim2.fromScale(.03,y) a.BackgroundColor3=bg a.TextColor3=color a.Font=Enum.Font.FredokaOne a.TextScaled=true a.Text=txt
  new("UICorner",a,"Round").CornerRadius=UDim.new(.14,0)
  new("UIStroke",a,"Outline").Thickness=3
  local p=new("UIPadding",a,"Inset") p.PaddingTop=UDim.new(.12,0) p.PaddingBottom=UDim.new(.12,0)
 end
 line("Title",.03,.16,"TOP DONORS",Color3.new(1,1,1),col("117549"))
 for i=1,5 do line("Place"..i,.22+.118*(i-1),.097,"#"..i.."       —       —",if i==1 then gold else light,col("124939")) end
 line("Status",.835,.13,"COMING SOON",gold,col("0a2c28"))
end

for _,x in {-1,1} do
 for _,z in {-1,1} do
  local f=base*B(x*15,0,z*32)
  for _,j in {-1,1} do
   local b=f*B(j*2.12,0,0)
   part(root,"Planter",b*B(0,.68,0),V(4.14,1.5,4.14),stone,true)
   part(root,"Lip",b*B(0,1.42,0),V(4.26,.32,4.26),light,true)
   part(root,"Topiary",b*B(0,2.54,0),V(3.53,2.22,3.53),col("53b82b"),true)
   part(root,"Leaves",b*B(0,3.7,0),V(2.83,.6,2.83),col("83d844"),true)
  end
  for _,o in {V(x*21,0,z*33),V(x*33,0,z*9.3)} do
   local b=base*B(o)
   part(root,"Foot",b*B(0,.35,0),V(2,.86,2),dark,true)
   part(root,"Lamp",b*B(0,2.15,0),V(1.31,3.7,1.31),dark,true)
   local lamp=part(root,"Amber",b*B(0,4.27,0),V(1.6,1.6,1.6),col("ffe595"),false,true)
   part(root,"Cap",b*B(0,5.2,0),V(1.94,.31,1.94),gold)
   local glow=new("PointLight",lamp,"Light") glow.Color=col("ffce72") glow.Range=11 glow.Brightness=.7
  end
 end
end
local paw=base*B(0,.39,28)
disc(root,"Medallion",paw,10,.13,light,true)
disc(root,"Paw",paw*B(0,.086,.75),3.65,.085,dark)
for i=1,4 do local x=i-2.5 disc(root,"Toe",paw*B(1.67*x,.09,-2.13+.51*x*x),1.4,.094,dark) end
local hues={["10 Enchanted Forest"]="38ff54",["11 Snowy Mountain"]="80e4ff",["12 Desert Canyon"]="ffb42d",["13 Volcanic Realm"]="ff4218",["14 Underwater Reef"]="00ffd4",["15 Mushroom Swamp"]="df49ff"}
local entrances=new("Folder",P,"BiomePortals")
local edits={}
for label,color in hues do
 local zone=assert(w:FindFirstChild(label,true),label)
 local feet={}
 for _,p in zone:GetChildren() do
  if p.Name=="Portal plinth" then table.insert(feet,p.Position) end
  if p.Name=="Portal spiral" or p.Name=="Portal radiant arc" or p.Name=="Portal light conduit" or p.Name=="Crest jewel" then
   table.insert(edits,{p,label,col(color)})
  end
 end
 assert(#feet==2,label)
 local at=(feet[1]+feet[2])*.5+V(0,8.35,0)
 vortex(entrances,label,CFrame.lookAt(at,V(center.X,at.Y,center.Z)),col(color),1.63)
end
assert(#entrances:GetChildren()==6)
assert(C:FindFirstChild("SellPetsPrompt",true) and C:FindFirstChild("PetHuntersMoneyBoardGui",true))
for _,o in board:GetDescendants() do assert(not o:IsA("LuaSourceContainer") and not o:IsA("ProximityPrompt")) end
local previous=new("Folder",backup,"BiomeAccents")
for label in hues do new("Folder",previous,label) end
if not apply then
 local info=tostring(sell.ShopCounter.Position).." "..tostring(upgrade:GetPivot()).." "..#edits
 L:Destroy() T:Destroy() P:Destroy() backup:Destroy() return info
end
backup.Parent=server
for _,item in edits do
 local p,label,color=table.unpack(item)
 if p.Name=="Portal spiral" then p.Parent=previous[label] else
  p:Clone().Parent=previous[label] p.Color=color
 end
end
for _,o in {w.Lobby,w.Portals,w.TrainingStations,oldF,template,D} do o.Parent=backup end
L.Parent=w T.Parent=w P.Parent=w
game:GetService("ChangeHistoryService"):SetWaypoint("Pet Hunters worlds plaza")
return backup.Name
end
local function finishShops()
local L=workspace.Lobby local R=L.WorldsPlaza local C=L.PlazaCommerce local T=workspace.TrainingStations
local B,V,A=CFrame.new,Vector3.new,CFrame.Angles
local col=Color3.fromHex
local gold=col("ffca32")
local function detail(m,cf,size,color)
 local p=Instance.new("Part") p.Name="Trim" p.Anchored=true p.CanQuery=false p.CanTouch=false p.CanCollide=false p.Size=size p.Color=color p.CFrame=cf p.Parent=m return p
end
for i,m in {C.TopDonorsDisplay,C.TopMoneyLeaderboard} do
 local box=m:GetBoundingBox()
 local direction=if i==1 then m.Screen.CFrame.RightVector else m.Leaderboard.CFrame.LookVector
 local origin=CFrame.lookAt(box.Position,box.Position+direction)
 local target=CFrame.lookAt(box.Position,box.Position+V(if i==1 then .33 else -.33,0,1))
 m:PivotTo(target*origin:Inverse()*m:GetPivot())
end
for _,v in C.TopDonorsDisplay:GetChildren() do
 if v:IsA("UnionOperation") then v.UsePartColor=true v.Color=gold
 elseif v:IsA("BasePart") and v.Name~="Screen" then v.Color=if v.Color.R>.8 then col("1fa368") else col("12573e") end
end
for _,p in R.WorldsGate:GetChildren() do if p.Name=="Worlds" then
 local gui=p:FindFirstChildOfClass("SurfaceGui")
 gui.CanvasSize=Vector2.new(460,118) gui.Title.Outline.Thickness=4 gui.Title.Size=UDim2.fromScale(.96,.98)
end end
for i,m in {C.PetSellStall,T.UpgradeStall} do
 local f=m.Nameplate.CFrame
 for _,g in m.Nameplate:GetChildren() do
  if g:IsA("SurfaceGui") then g.CanvasSize=Vector2.new(if i==1 then 335 else 490,118) g.Title.Outline.Thickness=4 end
 end
 local z=if i==1 then -2.48 else -3.27
 local at=f*B(0,-10.56,z)
 detail(m,at*B(0,0,.26),V(11.3,2.79,.33),col("72402c"))
 detail(m,at*B(0,1.49,-.14),V(12.34,.35,2),col("cc8849"))
 detail(m,at*B(0,0,-.37),V(4.4,2.84,.46),col("a35624"))
 for _,s in {-1,1} do detail(m,at*B(5.55*s,0,-.08),V(.71,2.93,.81),col("77412b")) end
 if i==1 then
  local function spot(x,y,d)
   local p=detail(m,at*B(x,y,-.68)*A(0,math.pi/2,0),V(.19,d,d),gold) p.Shape=Enum.PartType.Cylinder
  end
  spot(0,-.28,1.17) for j=1,4 do local x=j-2.5 spot(x*.62,.77-.16*x*x,.51) end
 else
  detail(m,at*B(0,-.2,-.7),V(.56,1.78,.23),gold)
  for _,s in {-1,1} do detail(m,at*B(s*.47,.48,-.71)*A(0,0,-s*.77),V(1.53,.55,.25),gold) end
 end
end
game:GetService("ChangeHistoryService"):SetWaypoint("Orient plaza displays and finish shops")
return "ok"
end
local function clearPaths()
local R=workspace.Lobby.WorldsPlaza
for _,v in R:GetChildren() do
 if not v:IsA("BasePart") then continue end
 local o=v.Position-Vector3.new(3650,0,1190)
 local sx,sz=math.sign(o.X),math.sign(o.Z)
 if math.abs(math.abs(o.Z)-32)<.05 and math.abs(o.X)>12 and math.abs(o.X)<18 then
  v.Position+=Vector3.new(-7.2*sx,0,6*sz)
 elseif math.abs(math.abs(o.Z)-33)<.05 and math.abs(math.abs(o.X)-21)<.05 then
  v.Position+=Vector3.new(-9*sx,0,7*sz)
 end
end
local backup=game.ServerStorage:FindFirstChildWhichIsA("Folder")
for _,v in game.ServerStorage:GetChildren() do if v.Name:match("^PlazaOriginals_") and v:FindFirstChild("UIverseTopDonators") then backup=v end end
for _,v in backup.UIverseTopDonators:GetDescendants() do
 if v:IsA("BaseScript") or v:IsA("ProximityPrompt") then v:SetAttribute("OriginalEnabled",v.Enabled) v.Enabled=false end
end
game:GetService("ChangeHistoryService"):SetWaypoint("Clear the radial paths and park donation scripts")
return "ok"
end
local backup=build()
if not apply then return backup end
finishShops()
clearPaths()
print(backup)
local L=workspace.Lobby local C=L.PlazaCommerce local T=workspace.TrainingStations local P=workspace.Portals
local exclusions=OverlapParams.new() exclusions.FilterType=Enum.RaycastFilterType.Include exclusions.FilterDescendantsInstances={L,T,P} exclusions.RespectCanCollide=true
local hits={}
for i=0,5 do local cf=CFrame.new(3650,783,1190)*CFrame.Angles(0,i*math.pi/3,0)*CFrame.new(66,0,0) for _,v in workspace:GetPartBoundsInBox(cf,Vector3.new(76,5,13.3),exclusions) do table.insert(hits,v.Name) end end
assert(#P.BiomePortals:GetChildren()==6)
for _,m in P.BiomePortals:GetChildren() do assert(#m.Portal.Attachment:GetChildren()==18) end
for _,p in C.TopDonorsDisplay:GetDescendants() do assert(not p:IsA("LuaSourceContainer") and not p:IsA("ProximityPrompt") and not p:IsA("GuiButton")) end
assert(C.PetSellStall.ShopCounter.SellPetsPrompt.Enabled and L.EquipmentCounter.EquipmentShopPrompt.Enabled and P.WorldTerminal.WorldTravelPrompt.Enabled)
assert(C:FindFirstChild("PetHuntersMoneyBoardGui",true) and C:FindFirstChild("PetHuntersMoneyBoardGuiBack",true))
return "Path collisions: "..#hits.." "..table.concat(hits,",")
