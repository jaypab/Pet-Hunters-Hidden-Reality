-- Blender field pack layouts. Each record stores shape/material, position, size, angle and optional slot name.
local packs = require(script.Parent.Config.BackpackConfig)
local layouts = game:GetService("HttpService"):JSONDecode([==[DATA]==])
local Models = {}
local neon=Enum.Material.Neon
local off=Color3.fromHex("181827")
local full=Color3.fromHex("ff4635")
for _,layout in pairs(layouts) do
    for k,v in pairs(layout[1]) do layout[1][k]=Color3.fromHex(v) end
end
function Models.Gauge(model,free,capacity)
    local colors=layouts[model:GetAttribute("PackId") or model.Name][1]
    for i=1,capacity do
        local led=model:FindFirstChild("Slot"..i)
        if led then
            local lit=i<=capacity-free
            led.Color=if free==0 then full elseif lit then colors.e else off
            led.Material=if lit then neon else Enum.Material.SmoothPlastic
        end
    end
end
function Models.Create(id)
    local layout=layouts[id]
    local colors=layout[1]
    local model=Instance.new("Model")
    model.Name=id
    model:SetAttribute("PackId",id)
    for i,row in ipairs(layout[2]) do
        local shape,key=row[1]:sub(1,1),row[1]:sub(2)
        local p=Instance.new("Part")
        p.Name=row[9] or (if i==1 then "Frame" elseif key=="e" then "Glow" else "Shell")
        p.Anchored=true
        p.CanCollide=false
        p.CanQuery=false
        p.CanTouch=false
        p.CastShadow=false
        p.Massless=true
        p.Color=colors[key]
        p.Material=if key=="e" then neon elseif key=="r" or key=="v" then Enum.Material.Metal else Enum.Material.SmoothPlastic
        local cf=CFrame.new(row[2],row[3],row[4])
        if shape=="c" then
            p.Shape=Enum.PartType.Cylinder
            p.Size=Vector3.new(row[7],row[5],row[6])
            p.CFrame=cf*CFrame.Angles(0,math.pi/2,0)
        else
            if shape=="s" then p.Shape=Enum.PartType.Ball end
            p.Size=Vector3.new(row[5],row[6],row[7])
            p.CFrame=cf*CFrame.Angles(0,0,math.rad(row[8]))
        end
        p.Parent=model
        if i==1 then model.PrimaryPart=p end
    end
    assert(model:FindFirstChild("Slot"..packs[id].Capacity),"Missing pack meter")
    return model
end
return Models
