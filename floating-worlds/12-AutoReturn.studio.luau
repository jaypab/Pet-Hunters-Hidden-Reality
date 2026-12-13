local apply=false
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local obj=game.ServerScriptService.PetHunters.Services.WorldService
local old=obj.Source
local a=assert(old:find("local function bindReturns()",1,true))
local b=assert(old:find("function Service:Init()",a,true))
local code=[==[-- Trigger from the character root inside the opening, never from pets or tools.
local function insideGate(gate: BasePart,position: Vector3): boolean
    local p=gate.CFrame:PointToObjectSpace(position)
    return math.abs(p.X)<=6 and math.abs(p.Z)<=3 and p.Y>=-3 and p.Y<=10
end
local function bindReturns()
    local map=workspace.PetHuntersMap
    local center=map.Portals.WorldTerminal.Position
    local destination=CFrame.lookAt(center+Vector3.new(0,0,9),center)
    local gates: {[number]: BasePart}={}
    for id,world in ipairs(Worlds) do
        if not Service:IsReady(id) then continue end
        local gate=map.Worlds[world.InstanceName].ReturnGate
        local prompt=gate:FindFirstChild("ReturnToPlaza")
        if prompt and prompt:IsA("ProximityPrompt") then prompt.Enabled=false end
        gates[id]=gate
    end
    local elapsed=0
    table.insert(returns,RunService.Heartbeat:Connect(function(dt)
        elapsed+=dt
        if elapsed<.05 then return end
        elapsed=0
        for _,player in Players:GetPlayers() do
            if pending[player] then continue end
            local id=player:GetAttribute("CurrentWorldId")
            local gate=if type(id)=="number" then gates[id] else nil
            if not gate or not gate.Parent then continue end
            local root=livingRoot(player)
            if not root or not insideGate(gate,root.Position) then continue end
            local profile=Data:Get(player)
            if not profile or not profile.UnlockedWorlds[tostring(id)] then continue end
            -- transfer sets pending before it can yield for streaming.
            task.spawn(transfer,player,destination,0,gate.Position,20)
        end
    end))
end
]==]
local src=old:sub(1,a-1)..code..old:sub(b)
local match="if pending[player] or os.clock()-(lastTravel[player] or -math.huge)<Config.TravelCooldown then"
local i,j=src:find(match,1,true)
assert(i)
src=src:sub(1,i-1).."local previous=lastTravel[player]\n    if pending[player] or (previous and (worldId>0 or previous.Id==0) and os.clock()-previous.At<Config.TravelCooldown) then"..src:sub(j+1)
local index,finish=src:find("lastTravel[player]=os.clock()",1,true)
assert(index)
src=src:sub(1,index-1).."lastTravel[player]={At=os.clock(),Id=worldId}"..src:sub(finish+1)
assert(loadstring(src))
local prompts={}
for _,m in workspace.Worlds:GetChildren() do
 local p=m.ReturnGate:FindFirstChild("ReturnToPlaza")
 if p and p:IsA("ProximityPrompt") then table.insert(prompts,p) end
end
if not apply then return #prompts end
local backup=Instance.new("Folder")
backup.Name="BeforeWalkThroughReturn_"..os.time()
backup.Parent=game.ServerStorage
obj:Clone().Parent=backup
game:GetService("ScriptEditorService"):UpdateSourceAsync(obj,function(current) assert(old==current) return src end)
for _,p in prompts do
 local copy=p:Clone() copy.Name=p.Parent.Parent.Name copy.Parent=backup
 p.Enabled=false
end
game:GetService("ChangeHistoryService"):SetWaypoint("Walk through biome portals")
return backup.Name
