local apply=false
local scripts={} for _,root in {game.ServerScriptService,game.ServerStorage.PetHunters,game.ReplicatedStorage.PetHunters,game.StarterPlayer.StarterPlayerScripts} do for _,s in root:GetDescendants() do if s:IsA("LuaSourceContainer") then scripts[s.Name]=s end end end 
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local world=scripts.WorldService
local controller=scripts.ProgressionController
assert(not controller.Parent:FindFirstChild("BiomeTravelWipe"))
local edits={}
local function replace(obj,old,new)
 local s=edits[obj] or obj.Source
 local a,b=s:find(old,1,true)
 assert(a and not s:find(old,b+1,true),old)
 edits[obj]=s:sub(1,a-1)..new..s:sub(b+1)
end
replace(world,"local pending={}",[[local pending={}
local wipe=Instance.new("RemoteEvent")
wipe.Name="BiomeTravelWipe"
local sequence=0
local covers: {[Player]: number}={}
local function covered(player: Player, token: any)
    if covers[player] and covers[player]==token then covers[player]=nil end
end]])
replace(world,[[    pending[player]=nil
    if not Data:Get(player) or root~=livingRoot(player) or (root.Position-origin).Magnitude>limit then return false,"Travel cancelled" end]],[[    local function valid()
        return Data:Get(player) and root==livingRoot(player) and (root.Position-origin).Magnitude<=limit
    end
    local token=0
    if worldId>0 and valid() then
        sequence+=1
        token=sequence
        covers[player]=token
        wipe:FireClient(player,"Cover",token,worldId,destination.Position)
        -- Only the server chooses and validates the destination. Missing FX cannot stall travel.
        local deadline=os.clock()+1.5
        while covers[player]==token and os.clock()<deadline do task.wait() end
        covers[player]=nil
    end
    pending[player]=nil
    if not valid() then
        if token>0 and player.Parent==Players then wipe:FireClient(player,"Cancel",token) end
        return false,"Travel cancelled"
    end]])
replace(world,'player:SetAttribute("CurrentWorldId",worldId)',[[player:SetAttribute("CurrentWorldId",worldId)
    if token>0 then wipe:FireClient(player,"Commit",token) end]])
replace(world,"    bindReturns()",[[    table.insert(returns,wipe.OnServerEvent:Connect(covered))
    wipe.Parent=Shared:WaitForChild("Remotes")
    bindReturns()]])
replace(world,"lastTravel[player]=nil end","covers[player]=nil; lastTravel[player]=nil end")
replace(world,"    table.clear(pending)",[[    wipe.Parent=nil
    table.clear(covers)
    table.clear(pending)]])
replace(controller,'    self.Request=remotes:WaitForChild("ProgressionRequest")',[[    self.ResetTravelWipe=require(script.Parent.BiomeTravelWipe).bind(self,remotes:WaitForChild("BiomeTravelWipe"))
    self.Request=remotes:WaitForChild("ProgressionRequest")]])
replace(controller,"    self.Destroyed=true",[[    self.Destroyed=true
    if self.ResetTravelWipe then self.ResetTravelWipe() end]])
local fx=[==[-- UIverse UIPackClient.wipe, adapted from Blade Strikers RewardTravelFX for Pet Hunters.
local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local Run=game:GetService("RunService")
local ink=Color3.fromRGB(18,18,26)
local FX={}

function FX.layout(size)
    local cell=math.max(90,math.sqrt(size.X*size.Y/320)*1.1)
    local cols,rows=math.ceil(size.X/cell)+1,math.ceil(size.Y/cell)+1
    while cols*rows>320 do
        cell*=1.1
        cols,rows=math.ceil(size.X/cell)+1,math.ceil(size.Y/cell)+1
    end
    return cell,cols,rows
end

function FX.bind(controller,remote)
    local player=Players.LocalPlayer
    local active
    local function clear(t)
        if t and t==active then
            active=nil
            if t.gui then t.gui:Destroy() end
        end
    end
    local function animate(t,closing)
        local layer=t.layer
        local cell,cols,rows=FX.layout(layer.AbsoluteSize)
        local duration=(cols+rows)*.012+.16
        layer:ClearAllChildren()
        for x=0,cols-1 do
            for y=0,rows-1 do
                local square=Instance.new("Frame")
                square.Name="WipeTile"
                square.BorderSizePixel=0
                square.BackgroundColor3=ink
                square.AnchorPoint=Vector2.new(.5,.5)
                square.Position=UDim2.fromOffset((x+.5)*cell,(y+.5)*cell)
                local full=UDim2.fromOffset(cell*1.45,cell*1.45)
                square.Size=if closing then UDim2.new() else full
                square.Rotation=if closing then 45 else 0
                square.Parent=layer
                local info=TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,(x+y)*.012)
                TweenService:Create(square,info,{
                    Size=if closing then full else UDim2.new(),
                    Rotation=if closing then 0 else 45,
                }):Play()
            end
        end
        layer.BackgroundTransparency=1
        task.wait(duration)
    end
    local function play(t)
        local gui=Instance.new("ScreenGui")
        t.gui=gui
        gui.Name="BiomeTravelWipe"
        gui.IgnoreGuiInset=true
        gui.ScreenInsets=Enum.ScreenInsets.None
        gui.ClipToDeviceSafeArea=false
        gui.ResetOnSpawn=false
        gui.DisplayOrder=100000
        local layer=Instance.new("Frame")
        t.layer=layer
        layer.Name="Wipe"
        layer.Size=UDim2.fromScale(1,1)
        layer.BackgroundColor3=ink
        layer.BackgroundTransparency=1
        layer.BorderSizePixel=0
        layer.Active=true
        layer.Parent=gui
        gui.Parent=player:WaitForChild("PlayerGui",1)
        Run.RenderStepped:Wait()
        if active~=t then return end
        animate(t,true)
        if active~=t then return end
        layer.BackgroundTransparency=0
        Run.RenderStepped:Wait()
        if active~=t then return end
        remote:FireServer(t.seq)
        local limit=os.clock()+4
        repeat
            if active~=t then return end
            local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if t.committed and root and (root.Position-t.destination).Magnitude<60
                and player:GetAttribute("CurrentWorldId")==t.id then break end
            task.wait(.03)
        until os.clock()>limit
        task.wait(.08)
        if active==t then animate(t,false) end
    end
    local function onEvent(phase,seq,id,destination)
        if phase~="Cover" then
            if active and active.seq==seq then
                if phase=="Commit" then active.committed=true else clear(active) end
            end
            return
        end
        clear(active)
        if controller.Owner.Settings.ReducedEffects then remote:FireServer(seq) return end
        local t={seq=seq,id=id,destination=destination}
        active=t
        task.delay(6,function() clear(t) end)
        local ok,err=pcall(play,t)
        clear(t)
        if not ok then warn("[BiomeTravelWipe]",err) end
    end
    table.insert(controller.Connections,remote.OnClientEvent:Connect(onEvent))
    local function reset() clear(active) end
    table.insert(controller.Connections,player.CharacterRemoving:Connect(reset))
    return reset
end
return FX]==]
assert(loadstring(fx))
for obj,src in edits do assert(loadstring(src)) end
if not apply then return "compiled" end
local backup=Instance.new("Folder")
backup.Name="BeforeBiomeWipe_"..os.time()
backup.Parent=game.ServerStorage
for obj in edits do obj:Clone().Parent=backup end
local module=Instance.new("ModuleScript")
module.Name="BiomeTravelWipe" module.Source=fx module.Parent=controller.Parent
for obj,src in edits do
 game:GetService("ScriptEditorService"):UpdateSourceAsync(obj,function(old)
  assert(old==backup[obj.Name].Source)
  return src
 end)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Biome travel checkerboard")
return backup.Name
