-- Hide distant worlds for this player only. Track streaming and direct world changes.
local player = game:GetService("Players").LocalPlayer
local worlds = workspace:WaitForChild("PetHuntersMap"):WaitForChild("Worlds")
local lighting = game:GetService("Lighting")
local saved = {}
local profiles = {
 [1]={1.65,.255,"c1e0ff"}, [2]={1.85,.265,"d5edff"},
 [3]={1.72,.25,"ffdfb1"}, [4]={2,.27,"d8b2af"},
 [5]={2.3,.29,"85e6fa"}, [6]={2,.27,"debcff"},
}
local active=-1
local original
local watched={}


local function hide(item)
 if saved[item] then return end
 if item:IsA("BasePart") or item:IsA("Decal") then
  saved[item] = {"LocalTransparencyModifier",item.LocalTransparencyModifier}
  item.LocalTransparencyModifier = 1
 elseif item:IsA("ParticleEmitter") or item:IsA("Trail") or item:IsA("Beam")
  or item:IsA("Light") or item:IsA("BillboardGui") or item:IsA("SurfaceGui")
  or item:IsA("Highlight") or item:IsA("Smoke") or item:IsA("Fire") or item:IsA("Sparkles") then
  saved[item] = {"Enabled",item.Enabled}
  item.Enabled = false
  if item:IsA("ParticleEmitter") or item:IsA("Trail") then item:Clear() end
 end
end

local function restore(item)
 local entry = saved[item]
 if entry then
  saved[item] = nil
  item[entry[1]] = entry[2]
 end
end


local function stop(model)
 local hooks=watched[model]
 if not hooks then return end
 watched[model]=nil
 for _,hook in hooks do hook:Disconnect() end
 for _,item in model:GetDescendants() do restore(item) end
end

local harbor=workspace:WaitForChild("SkyHarbor")
local function refresh(model)
 local plaza=model.Parent==harbor and model.Name=="CloudHorizon"
 if not model:IsA("Model") or (model.Parent~=worlds and not plaza) then return end
 if (plaza and active==0) or (active>0 and model:GetAttribute("WorldId")==active) then
  stop(model)
 elseif not watched[model] then
  watched[model]={
   model.DescendantAdded:Connect(function(item)
    if watched[model] and item:IsDescendantOf(model) then hide(item) end
   end),
   model.DescendantRemoving:Connect(function(item)
    restore(item)
   end),
  }
  for _,item in model:GetDescendants() do hide(item) end
 end
end

local function update()
 local now=player:GetAttribute("CurrentWorldId") or 0
 if now==active then return end
 active=now
 local horizon=harbor:FindFirstChild("CloudHorizon")
 if horizon then refresh(horizon) end
 for _,model in worlds:GetChildren() do refresh(model) end
 local profile=profiles[now]
 if profile then
  local atm=lighting:FindFirstChildOfClass("Atmosphere")
  if atm then
   if not original or original[1]~=atm then original={atm,atm.Haze,atm.Density,atm.Color} end
   atm.Haze,atm.Density,atm.Color=profile[1],profile[2],Color3.fromHex(profile[3])
  end
 elseif original then
  local atm=original[1]
  if atm.Parent then atm.Haze,atm.Density,atm.Color=original[2],original[3],original[4] end
  original=nil
 end
end

local idHooks={}
local function added(model)
 if not model:IsA("Model") or idHooks[model] then return end
 idHooks[model]=model:GetAttributeChangedSignal("WorldId"):Connect(function() refresh(model) end)
 refresh(model)
end
harbor.ChildAdded:Connect(refresh)
harbor.ChildRemoved:Connect(stop)
worlds.ChildAdded:Connect(added)
worlds.ChildRemoved:Connect(function(model)
 stop(model)
 if idHooks[model] then idHooks[model]:Disconnect() idHooks[model]=nil end
end)
player:GetAttributeChangedSignal("CurrentWorldId"):Connect(update)
update()
for _,model in worlds:GetChildren() do added(model) end
