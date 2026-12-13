local list=workspace.Worlds:GetChildren()
local min=math.huge
local function extent(m,dir)
 local max=-math.huge
 for _,p in m:GetDescendants() do
  if p:IsA("BasePart") and p.Transparency<1 and p.Name~="Mist" then
   local f=p.CFrame
   local size=p.Size
   local projected=(math.abs(dir:Dot(f.XVector))*size.X+math.abs(dir:Dot(f.YVector))*size.Y+math.abs(dir:Dot(f.ZVector))*size.Z)/2
   max=math.max(max,dir:Dot(p.Position)+projected)
  end
 end
 return max
end
for i,a in list do for j,b in list do if j>i then
 local dir=((b:GetPivot().Position-a:GetPivot().Position)*Vector3.new(1,0,1)).Unit
 min=math.min(min,-extent(b,-dir)-extent(a,dir))
end end end
return math.floor(min)
