-- Volcanic Realm, cosmetic detail outside the playable area.
local m=workspace.Worlds.Biome4
local g=m.Skyline
assert(not g:FindFirstChild("Caldera"))
local f=m:GetPivot()
local rng=Random.new(9623)
local function r(a,b) return rng:NextNumber(a,b) end
local function block(cf,size,col,glow)
 local p=Instance.new("Part")
 p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false
 p.Name="Caldera" p.Size=size p.CFrame=cf
 p.Color=Color3.fromHex(col)
 p.Material=if glow then Enum.Material.Neon else Enum.Material.Slate
 p.Parent=g
 return p
end
local V,C=Vector3.new,CFrame.new
local count=0
for _,p in g:GetChildren() do
 if p.Name=="Falls" then
  local tint=r(0,1)
  p.Color=Color3.fromHex("ff3910"):Lerp(Color3.fromHex("ff8410"),tint*.64)
  p.Material=Enum.Material.SmoothPlastic
  local side=if p.Size.Y>0 and f:PointToObjectSpace(p.Position).Z<0 then 1 else -1
  for j=1,3 do
   local len=r(.06,.29)*p.Size.Y
   local y=r(-.34,.34)*p.Size.Y
   block(p.CFrame*C(0,y,1.52*side),V(r(.8,2.4),len,.18),if j==1 then "ffb331" else "ff6016",true)
  end
  count+=1
 end
end
local center=f*C(0,0,549)
for i=0,23 do
 local angle=i*math.pi/12
 local radial=center*CFrame.Angles(0,angle,0)
 local height=r(255,271)
 block(radial*C(0,32,101),V(37,165,35),"413646").Name="Lower vent"
 for j=0,4 do
  local top=height-32*j
  local depth=45+j*14
  block(radial*C(0,top-22,depth),V(19+4*j,44,28),if j%2==0 then "463643" else "392f40")
  if i%4==1 then block(radial*C(0,top-18,depth+14),V(4,38,1),"ff5619",true) end
 end
 block(radial*C(0,height-4,45),V(19,8,24),"833527")
end
block(center*C(0,263,0),V(74,3,74),"ff691a",true)
for i=1,24 do
 local size=r(1,4)
 block(center*C(r(-33,33),r(268,299),r(-39,39)),V(size,size,size),"ff9d23",true)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Volcanic Realm caldera")
return count
