-- One-time rebuild after 03. Keep the original scenery and all travel markers together.
local apply=false
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local V,C=Vector3.new,CFrame.new
local function folder(parent,name)
 local a=Instance.new("Folder") a.Name=name a.Parent=parent return a
end
local backup=folder(nil,"BeforeSkyCliffs_"..os.time())
local function finish(m)
 local f=m:GetPivot()
 local id=m:GetAttribute("WorldId")
 local rock=m.SkyCliffs["Floating rock"]
 local rand=Random.new(825+id)
 local function r(a,b) return rand:NextNumber(a,b) end
 for _,p in rock:GetChildren() do
  local v=f:PointToObjectSpace(p.Position)
  if p.Name=="Root" then
   local scale=math.max(0,1-(math.abs(v.Z-80)/330)^2)
   local h=22+64*scale+r(-10,12)
   p.Size=Vector3.new(p.Size.X*(.58+.42*scale),h,16)
   p.CFrame=f*CFrame.new(v.X,-69-h/2,v.Z)
   if scale>.38 then
    local q=p:Clone()
    q.Name="Core"
    local d=18+scale*47+r(-15,14)
    q.Size=Vector3.new(p.Size.X*.59,d+30,16)
    q.CFrame=f*CFrame.new(v.X,-69-h+15-d/2,v.Z)
    q.Parent=rock
   end
  elseif p.Name=="Overhang" and (id==1 or id==6 or id==5) then
   p.Color=p.Color:Lerp(Color3.fromHex(if id==5 then "1889a9" else "396b38"),r(.12,.46))
  end
 end
end
local plans={}
-- ground, lip, outcrop, highlight, shadow, canopy, accent
local colors={
 {"609964","91ce42","60824a","89b844","414665","37882a","82d21d"},
 {"d6eeff","f8fdff","697eaa","ebf8ff","41517b","16695e","f7ffff"},
 {"ecb36b","ffc364","b64b26","ff9434","79403e","389949","8bce36"},
 {"494a5f","69657a","353143","584658","252338","fa4414","ffb12b"},
 {"ebb369","31d7ce","187d9e","44e2cb","324e83","f85086","ffc035"},
 {"28648b","88c632","43385c","6d9e35","343455","983bec","efadff"}
}
for _,m in workspace.Worlds:GetChildren() do
 local id=m:GetAttribute("WorldId")
 if not colors[id] then continue end
 assert(m.RoundedTerrain and not m:FindFirstChild("SkyCliffs"))
 local f=m:GetPivot()
 local c=colors[id]
 local g=folder(nil,"SkyCliffs")
 local rock=folder(g,"Floating rock")
 local grass=folder(g,"Hunting ground")
 local ridge=folder(g,"Headlands")
 local grove=folder(g,"Grove")
 local rng=Random.new(137*id+11)
 local function r(a,b) return rng:NextNumber(a,b) end
 local function block(parent,n,x,y,z,w,h,d,col,solid)
  local p=Instance.new("Part")
  p.Name=n p.Anchored=true p.CanCollide=solid==true p.CanQuery=p.CanCollide p.CanTouch=false
  p.Size=V(w,h,d) p.CFrame=f*C(x,y+h/2,z)
  p.Color=Color3.fromHex(col) p.Material=Enum.Material.Plastic p.Parent=parent
  return p
 end
 local function tint(hex,amt)
  local a=Color3.fromHex(hex)
  return a:Lerp(if amt<0 then Color3.new() else Color3.new(1,1,1),math.abs(amt)):ToHex()
 end
 local rows={}
 local function width(z,s)
  local u=math.abs((z-80)/384)
  local base=468*(1-u^2.14)^(1/2.14)
  local noise=math.sin(z/53+id+s)*13+math.cos(z/26+2*s)*9+math.sin(z/10+id)*4
  local min=if z>=-280 and z<=264 then (z+405)*.578+8 else 45
  return math.ceil(math.max(min,base+noise)/8)*8
 end
 for i=1,48 do
  local z=-312+16*i
  local l,h=width(z,-1),width(z,1)
  rows[i]={l,h}
  local x,w=(h-l)/2,h+l
  block(rock,"Shelf",x,-35,z,w,34,16,"535679",true)
  block(rock,"Basalt",x,-72,z,w*.92,39,16,c[5])
  if i>3 and i<46 then
   local depth=r(108,139)
   block(rock,"Root",x,-depth,z,w*.68,depth-70,16,"303552")
  end
  local inner=if z>=-280 and z<=264 then (z+405)*.578 else 0
  if inner>0 then block(grass,"Seam",0,-1.4,z,2*inner,1.34,16,c[1],true) end
  for _,s in {-1,1} do
   local edge=if s==1 then h else l
   local w2=edge-inner
   assert(w2>0)
   local p=block(grass,"Island turf",s*(edge+inner)/2,-1.5,z,w2,1.47,16,tint(c[1],r(-.025,.027)),true)
   if w2>16 then p:SetAttribute("SpawnFloor",true) end
  end
 end
 -- Interlocking columns follow the actual boundary, including both end caps.
 local function column(x,z)
  local w,d=r(24,43),r(24,43)
  local y=r(.2,2.6)
  local deep=r(34,81)
  block(rock,"Column",x,-deep,z,w,deep-6,d,tint(if id==5 then "23678d" else "636987",r(-.21,.15)),true)
  block(rock,"Overhang",x,-7,z,w+1,7+y,d+1,tint(c[2],r(-.07,.05)),true).TopSurface=Enum.SurfaceType.Studs
  local a=r(.82,.91)
  block(rock,"Broken basalt",x*a,-deep-33,80+(z-80)*a,w*.95,deep+12,d,c[5])
  if r(0,1)<.2 then
   local t=r(9,22)
   block(rock,"Mineral",x*1.022,-t-5,80+(z-80)*1.022,9,t,10,c[2])
  end
 end
 for j,s in {-1,1} do
  local last=0
  for i,row in rows do
   local z=-312+i*16
   local edge=row[j]
   local n=math.ceil(math.abs(edge-last)/20)
   for k=1,n-1 do column(s*(last+(edge-last)*k/n),z-8) end
   column(s*edge,z)
   last=edge
  end
  for x=0,last-10,19 do column(x*s,460) end
 end
 -- Broken crags rise behind the landmarks, with clear approaches to the gate.
 local function crag(x,z,w,d,h)
  local height=h
  local n=if h>51 then 4 elseif h>21 then 3 else 2
  for j=1,n do
   local k=1-(j-1)*.16
   local y=(j-1)*height/n
   block(ridge,"Bluff",x,y-.4,z,w*k,height/n+.42,d*k,tint(c[3],r(-.14,.12)),true)
   if j==n or id==3 then
    block(ridge,"Crest",x,y+height/n-.2,z,w*k+1,math.min(5,h*.12),d*k+1,tint(c[4],r(-.05,.06)),true).TopSurface=Enum.SurfaceType.Studs
   end
  end
 end
 local function plant(x,z,k)
  local function b(a,y,t,w,h,d,col)
   return block(grove,"Grove detail",x+a*k,y*k-.12,z+t*k,w*k,h*k,d*k,col,true)
  end
  if id==1 then
   b(0,0,0,8,30,8,"77482b")
   for j=1,5 do
    local a=math.pi*j/2
    local dx,dz=math.sin(a)*11,math.cos(a)*11
    if j==5 then dx,dz=0,0 end
    local y=if j==5 then 40 else r(20,27)
    b(dx,y,dz,24,16,24,tint(c[6],r(-.12,.15)))
    b(dx,y+14,dz,23,5,23,tint(c[7],r(-.2,.08))).TopSurface=Enum.SurfaceType.Studs
   end
  elseif id==2 then
   b(0,0,0,6,23,6,"6f442d")
   for j=0,3 do
    local w=37-j*8
    b(0,9+j*10,0,w,9,w,c[6])
    b(0,16+j*10,0,w-3,6,w-3,c[7])
   end
  elseif id==3 then
   b(0,0,0,7,34,7,c[6])
   for _,s in {-1,1} do b(s*6,12+s*3,0,11,5,5,c[6]) b(s*10,13+s*3,0,5,10,5,c[7]) end
  elseif id==4 then
   for j=-1,1 do
    local h=if j==0 then 32 else r(9,21)
    b(j*7,0,0,7,h,8,"b32924")
    b(j*7,h,0,5,5,6,c[6]).Material=Enum.Material.Neon
   end
  elseif id==5 then
   local hue=({"ff5290","ffac21","9963ef","23e4c6"})[rng:NextInteger(1,4)]
   for j=-2,2 do
    local h=r(9,31)
    b(6*j,0,4*math.sin(j*3),5,h,5,hue)
    b(6*j,h,4*math.sin(j*3),5.5,2,5.5,"ffe6ad")
   end
  else
   b(0,0,0,11,31,11,"e7c6b4")
   b(0,27,0,39,5,39,"f9c9ff")
   b(0,32,0,43,7,43,c[6])
   b(0,39,0,33,6,33,"af49ef")
   b(0,45,0,21,5,21,"ce6bff")
   for j=1,5 do local a=j*1.57 b(13*math.cos(a),45,13*math.sin(a),5,1.3,5,"fffaff") end
  end
 end
 local peak=({49,132,84,106,52,47})[id]
 for _,a in {{-172,342,.7},{-70,383,1},{92,365,.78},{188,335,.55},{-355,40,.53},{346,112,.66},{233,-128,.34},{-232,-123,.4}} do
  for j=1,8 do
   local angle=j*2.4
   local radius=math.sqrt(j-1)*21
   crag(a[1]+math.sin(angle)*radius,a[2]+math.cos(angle)*radius,r(39,74),r(38,68),peak*a[3]*(1-radius/91)*r(.72,1.28))
  end
 end
 for _,s in {-1,1} do
  for _,a in {{142,-193},{235,-42},{311,192},{105,293},{292,5},{309,-72},{374,171},{136,-95},{206,55}} do
   local x,z=s*(a[1]+r(-10,10)),a[2]+r(-14,14)
   local scale=r(.81,1.63)
   if id==6 or id==5 then
    for j=1,3 do
     local size=r(41,77)
     block(ridge,"Bank",x+r(-16,16),-.5,z+r(-14,14),size,r(.9,2.3),size*.72,tint(c[4],r(-.16,.12)),true)
    end
   end
   plant(x,z,scale)
   for j=1,rng:NextInteger(2,4) do
    local angle=2.4*j
    local xx,zz=x+math.cos(angle)*32,z+math.sin(angle)*32
    if math.abs(xx)>(zz+395)*.577+9 or zz>272 then
     if j%2==0 then plant(xx,zz,r(.32,.71))
     else crag(xx,zz,r(12,27),r(11,24),r(4,16)) end
    end
   end
  end
 end
 for j=1,15 do
  local angle=j*2.4
  for k=-2,2 do
   local x=math.cos(angle)*r(452,489)+k*18
   local z=80+math.sin(angle)*r(373,414)+k*7
   local p=block(rock,"Mist",x,r(-100,-72),z,r(50,89),r(32,56),r(52,85),"f8fcff")
   local mesh=Instance.new("SpecialMesh") mesh.MeshType=Enum.MeshType.Sphere mesh.Parent=p
   p.CastShadow=false p.Transparency=.09
  end
 end
 local center=V(3650,f.Y,1190)
 local dest=center+f.ZVector*(1790+id%2*70)
 local shift=dest-f.Position
 table.insert(plans,{m=m,g=g,rows=rows,f=f,shift=shift})
end
assert(#plans==6)
local report={}
for _,p in plans do
 local pt=p.f.Position+p.shift
 local nearest=math.huge
 for _,q in plans do
  if q~=p then nearest=math.min(nearest,((pt-q.f.Position-q.shift)*V(1,0,1)).Magnitude) end
 end
 assert(nearest>1360)
 table.insert(report,p.m.Name.." "..#p.g:GetDescendants().." nearest "..math.floor(nearest))
end
if not apply then for _,p in plans do p.g:Destroy() end return table.concat(report,"\n") end
backup.Parent=game.ServerStorage
for _,p in plans do
 local m=p.m
 local old=folder(backup,m.Name)
 old:SetAttribute("OriginalPivot",p.f)
 m.RoundedTerrain.Parent=old
 local region=m.HuntingBounds
 region:Clone().Parent=old
 region.Size=V(1024,200,768)
 region.CFrame=p.f*C(0,0,80)
 region:SetAttribute("ShoreWidths",game.HttpService:JSONEncode(p.rows))
 p.g.Parent=m
 m:PivotTo(p.f+p.shift)
 finish(m)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Detached sky islands")
return backup.Name.." "..table.concat(report,"\n")
