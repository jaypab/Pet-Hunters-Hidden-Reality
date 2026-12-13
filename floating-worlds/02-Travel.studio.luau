local apply=false
local scripts={} for _,root in {game.ServerScriptService,game.ServerStorage.PetHunters,game.ReplicatedStorage.PetHunters,game.StarterPlayer.StarterPlayerScripts} do for _,s in root:GetDescendants() do if s:IsA("LuaSourceContainer") then scripts[s.Name]=s end end end local changes={}
local function swap(n,from,to)
 local obj=assert(scripts[n],n)
 local s=changes[obj] or obj.Source
 local a,b=s:find(from,1,true)
 assert(a and not s:find(from,b+1,true),n.." changed "..from:sub(1,55))
 changes[obj]=s:sub(1,a-1)..to..s:sub(b+1)
end
swap("WorldConfig",[====[local worlds = {}
worlds[1]={Name="Enchanted Forest",InstanceName="WhisperingForest",Price=0,Available=true,Bounds={MinX=-400,MaxX=400,MinZ=137.15,MaxZ=654,HalfWidthSlope=0.577350269,ReferenceFrame=CFrame.new(3650,779,1190,-0.8660253882408142,0,-0.5000000596046448,0,1,0,0.5000000596046448,0,-0.8660253882408142)},Weights={["PEGASUS"]=1,["Bunny"]=1,["English Bulldog"]=1,["Binturong"]=1,["Cat"]=1,["Bear"]=1,["Pigeon"]=1,["STEGOSAURUS"]=1,["Kookaburra"]=1,["Koala"]=1,["Owl"]=1,["Anteater"]=1,["Quokka"]=1,["QILIN"]=1,["Kitsune"]=1,["Brachiosaurus"]=1,["MICRORAPTOR"]=1,["Cavalier King Charles Spaniel"]=1,["Tanuki"]=1,["Cassowary"]=1,["Triceratops"]=1,["Horse"]=1,["Pony"]=1,["Maltese"]=1,["Badger"]=1,["Bull"]=1,["Parrot"]=1,["Gorilla"]=1,["Unicorn"]=1,["GoldenRetriver"]=1,["Hamster"]=1,["YI_QI"]=1,["GuiennaPig"]=1,["Fossa"]=1,["Great Dane"]=1,["BichonFrise"]=1,["Chicken"]=1,["Amphiptere"]=1,["Tiger"]=1,["Boston Terrier"]=1,["Cow"]=1,["Papillon"]=1,["ARCHAEOPTERYX"]=1}}
worlds[2]={Name="Snowy Mountain",InstanceName="Biome2",Price=0,Available=true,Bounds={MinX=-400,MaxX=400,MinZ=137.15,MaxZ=654,HalfWidthSlope=0.577350269,ReferenceFrame=CFrame.new(3650,779,1190,1.1920928955078125e-07,0,-1,0,1,0,1,0,1.1920928955078125e-07)},Weights={["Goat"]=1,["CALADRIUS"]=1,["Raiju"]=1,["HARPY"]=1,["Yak"]=1,["Wolf"]=1,["THUNDERBIRD"]=1,["ARGENTAVIS"]=1,["Polar Bear"]=1,["Fenrir"]=1,["ChowChow"]=1,["Albatross"]=1,["Mamoth"]=1,["SABER_TOOTHED_TIGER"]=1,["ROC"]=1,["Seal"]=1,["SIMURGH"]=1,["Akita"]=1,["Llama"]=1,["GRIFFIN"]=1}}
worlds[3]={Name="Desert Canyon",InstanceName="Biome3",Price=0,Available=true,Bounds={MinX=-400,MaxX=400,MinZ=137.15,MaxZ=654,HalfWidthSlope=0.577350269,ReferenceFrame=CFrame.new(3650,779,1190,0.8660255074501038,0,-0.4999999403953552,0,1,0,0.4999999403953552,0,0.8660255074501038)},Weights={["Caracal"]=1,["Jackal"]=1,["Lizard"]=1,["Gallimimus"]=1,["Jackalope"]=1,["Emu"]=1,["Australian Cattle Dog"]=1,["Aardvark"]=1,["Chupacabra"]=1,["Giraffee"]=1,["TripleCobra"]=1,["Kangaroo"]=1,["MANTICORE"]=1,["Lion"]=1,["SPHINX"]=1,["QUETZALCOATLUS"]=1,["Dingo"]=1,["Hyena"]=1,["Zebra"]=1,["HoneyBadger"]=1,["Velicoraptor"]=1,["Cobra"]=1,["Ostrich"]=1,["Elephant"]=1,["SecretaryBird"]=1,["AZHDARCHID"]=1,["Serval"]=1}}
worlds[4]={Name="Volcanic Realm",InstanceName="Biome4",Price=0,Available=true,Bounds={MinX=-400,MaxX=400,MinZ=137.15,MaxZ=654,HalfWidthSlope=0.577350269,ReferenceFrame=CFrame.new(3650,779,1190,0.8660253286361694,0,0.5000001192092896,0,1,0,-0.5000001192092896,0,0.8660253286361694)},Weights={["MINOTAUR"]=1,["WINGED_IMP"]=1,["GARUDA"]=1,["Ankylosaurus"]=1,["COCKATRICE"]=1,["PTERANODON"]=1,["T-Rex"]=1,["CERBERUS"]=1,["CLASSICDRAGON"]=1,["CHIREMA"]=1,["GARGOYLE_BAT"]=1,["WYVERN"]=1,["PTERODACTYL"]=1}}
worlds[5]={Name="Underwater Reef",InstanceName="Biome5",Price=0,Available=true,Bounds={MinX=-400,MaxX=400,MinZ=137.15,MaxZ=654,HalfWidthSlope=0.577350269,ReferenceFrame=CFrame.new(3650,779,1190,-1.7881393432617188e-07,0,1,0,1,0,-1,0,-1.7881393432617188e-07)},Weights={["stingray"]=1,["Wrasse"]=1,["MantisShrimp"]=1,["Jellyfish"]=1,["GoblinShark"]=1,["LEVIATHAN"]=1,["Surgeonfish"]=1,["cowfish"]=1,["KRAKEN"]=1,["hawkfish"]=1,["PLESIOSAUR"]=1,["Crab"]=1,["tuna"]=1,["CoralGoby"]=1,["Shark"]=1,["Nautilus"]=1,["Boxfish"]=1,["sailfish"]=1,["Mosasaurus"]=1,["Anglerfish"]=1,["Whale"]=1,["MEGALODON"]=1,["Swordfish"]=1,["Mandarinfish"]=1,["Blobfish"]=1,["pufferfish"]=1,["DumboOctopus"]=1,["GiantIsopod"]=1,["wobbegong"]=1,["FangtoothFish"]=1,["Seahorse"]=1,["Butterflyfish"]=1,["Regal"]=1,["LeafySeaDragon"]=1,["trumpet"]=1,["Cuttlefish"]=1,["Moorish idol"]=1,["Lionfish"]=1,["barracuda"]=1}}
worlds[6]={Name="Mushroom Swamp",InstanceName="Biome6",Price=0,Available=true,Bounds={MinX=-400,MaxX=400,MinZ=137.15,MaxZ=654,HalfWidthSlope=0.577350269,ReferenceFrame=CFrame.new(3650,779,1190,-0.8660253882408142,0,0.5,0,1,0,-0.5,0,-0.8660253882408142)},Weights={["STYMPHALIANBIRD"]=1,["Goldfish"]=1,["Snail"]=1,["Dullahan"]=1,["DIMETRODON"]=1,["archerfish"]=1,["Turtle"]=1,["Snake"]=1,["HYDRA"]=1,["Kappa"]=1,["Spinosaurus"]=1,["Bunyip"]=1,["Frog"]=1,["Bat"]=1,["PREHISTORIC_DRAGONFLY"]=1,["Muscovy Duck"]=1,["Crocodile"]=1,["Capybara"]=1,["Lindworm"]=1,["Shoebill"]=1,["PREHISTORIC_MOTH"]=1,["MOTHMAN"]=1}}
return table.freeze(worlds)]====],[====[-- Append stable sequential IDs. Each InstanceName matches a Model in Workspace.Worlds.
-- Bounds come from HuntingBounds at startup. Omit Weights to include all pets with the new WorldId.
local worlds = {}
worlds[1]={Name="Enchanted Forest",InstanceName="WhisperingForest",Price=0,Available=true,Weights={["PEGASUS"]=1,["Bunny"]=1,["English Bulldog"]=1,["Binturong"]=1,["Cat"]=1,["Bear"]=1,["Pigeon"]=1,["STEGOSAURUS"]=1,["Kookaburra"]=1,["Koala"]=1,["Owl"]=1,["Anteater"]=1,["Quokka"]=1,["QILIN"]=1,["Kitsune"]=1,["Brachiosaurus"]=1,["MICRORAPTOR"]=1,["Cavalier King Charles Spaniel"]=1,["Tanuki"]=1,["Cassowary"]=1,["Triceratops"]=1,["Horse"]=1,["Pony"]=1,["Maltese"]=1,["Badger"]=1,["Bull"]=1,["Parrot"]=1,["Gorilla"]=1,["Unicorn"]=1,["GoldenRetriver"]=1,["Hamster"]=1,["YI_QI"]=1,["GuiennaPig"]=1,["Fossa"]=1,["Great Dane"]=1,["BichonFrise"]=1,["Chicken"]=1,["Amphiptere"]=1,["Tiger"]=1,["Boston Terrier"]=1,["Cow"]=1,["Papillon"]=1,["ARCHAEOPTERYX"]=1}}
worlds[2]={Name="Snowy Mountain",InstanceName="Biome2",Price=0,Available=true,Weights={["Goat"]=1,["CALADRIUS"]=1,["Raiju"]=1,["HARPY"]=1,["Yak"]=1,["Wolf"]=1,["THUNDERBIRD"]=1,["ARGENTAVIS"]=1,["Polar Bear"]=1,["Fenrir"]=1,["ChowChow"]=1,["Albatross"]=1,["Mamoth"]=1,["SABER_TOOTHED_TIGER"]=1,["ROC"]=1,["Seal"]=1,["SIMURGH"]=1,["Akita"]=1,["Llama"]=1,["GRIFFIN"]=1}}
worlds[3]={Name="Desert Canyon",InstanceName="Biome3",Price=0,Available=true,Weights={["Caracal"]=1,["Jackal"]=1,["Lizard"]=1,["Gallimimus"]=1,["Jackalope"]=1,["Emu"]=1,["Australian Cattle Dog"]=1,["Aardvark"]=1,["Chupacabra"]=1,["Giraffee"]=1,["TripleCobra"]=1,["Kangaroo"]=1,["MANTICORE"]=1,["Lion"]=1,["SPHINX"]=1,["QUETZALCOATLUS"]=1,["Dingo"]=1,["Hyena"]=1,["Zebra"]=1,["HoneyBadger"]=1,["Velicoraptor"]=1,["Cobra"]=1,["Ostrich"]=1,["Elephant"]=1,["SecretaryBird"]=1,["AZHDARCHID"]=1,["Serval"]=1}}
worlds[4]={Name="Volcanic Realm",InstanceName="Biome4",Price=0,Available=true,Weights={["MINOTAUR"]=1,["WINGED_IMP"]=1,["GARUDA"]=1,["Ankylosaurus"]=1,["COCKATRICE"]=1,["PTERANODON"]=1,["T-Rex"]=1,["CERBERUS"]=1,["CLASSICDRAGON"]=1,["CHIREMA"]=1,["GARGOYLE_BAT"]=1,["WYVERN"]=1,["PTERODACTYL"]=1}}
worlds[5]={Name="Underwater Reef",InstanceName="Biome5",Price=0,Available=true,Weights={["stingray"]=1,["Wrasse"]=1,["MantisShrimp"]=1,["Jellyfish"]=1,["GoblinShark"]=1,["LEVIATHAN"]=1,["Surgeonfish"]=1,["cowfish"]=1,["KRAKEN"]=1,["hawkfish"]=1,["PLESIOSAUR"]=1,["Crab"]=1,["tuna"]=1,["CoralGoby"]=1,["Shark"]=1,["Nautilus"]=1,["Boxfish"]=1,["sailfish"]=1,["Mosasaurus"]=1,["Anglerfish"]=1,["Whale"]=1,["MEGALODON"]=1,["Swordfish"]=1,["Mandarinfish"]=1,["Blobfish"]=1,["pufferfish"]=1,["DumboOctopus"]=1,["GiantIsopod"]=1,["wobbegong"]=1,["FangtoothFish"]=1,["Seahorse"]=1,["Butterflyfish"]=1,["Regal"]=1,["LeafySeaDragon"]=1,["trumpet"]=1,["Cuttlefish"]=1,["Moorish idol"]=1,["Lionfish"]=1,["barracuda"]=1}}
worlds[6]={Name="Mushroom Swamp",InstanceName="Biome6",Price=0,Available=true,Weights={["STYMPHALIANBIRD"]=1,["Goldfish"]=1,["Snail"]=1,["Dullahan"]=1,["DIMETRODON"]=1,["archerfish"]=1,["Turtle"]=1,["Snake"]=1,["HYDRA"]=1,["Kappa"]=1,["Spinosaurus"]=1,["Bunyip"]=1,["Frog"]=1,["Bat"]=1,["PREHISTORIC_DRAGONFLY"]=1,["Muscovy Duck"]=1,["Crocodile"]=1,["Capybara"]=1,["Lindworm"]=1,["Shoebill"]=1,["PREHISTORIC_MOTH"]=1,["MOTHMAN"]=1}}
-- Example: worlds[7]={Name="New Island",InstanceName="Biome7",Price=0,Available=true}
return table.freeze(worlds)]====])
swap("ServerBootstrap",[====[local forest = worlds and worlds:FindFirstChild("WhisperingForest")
if not map and forest and forest:FindFirstChild("SkyboundWorldBounds") then]====],[====[if not map and worlds and workspace:FindFirstChild("SkyHarbor") then]====])
swap("ServerBootstrap",[====[    local bounds = map.Worlds.WhisperingForest.SkyboundWorldBounds
    local world = require(game.ReplicatedStorage.PetHunters.Config.WorldConfig)[1]
    world.Bounds.ReferenceFrame = bounds.CFrame
    world.Bounds.MinZ = bounds:GetAttribute("InnerDepth")
    world.Bounds.MaxZ = bounds:GetAttribute("OuterDepth")
    world.Bounds.MinX = -400
    world.Bounds.MaxX = 400
    world.Bounds.HalfWidthSlope = bounds:GetAttribute("WidthScale")
]====],[====[    -- Read geometry from the placed models before any spawn or travel services start.
    local shared=game.ReplicatedStorage.PetHunters
    local catalog=require(shared.Config.WorldConfig)
    local pets=require(shared.Config.PetConfig)
    local inBounds=require(shared.CaptureMath).InBounds
    for id,world in ipairs(catalog) do
        local island=map.Worlds:FindFirstChild(world.InstanceName)
        local region=island and island:FindFirstChild("HuntingBounds")
        local arrival=island and island:FindFirstChild("Arrival")
        local gate=island and island:FindFirstChild("ReturnGate")
        if not (region and region:IsA("BasePart") and arrival and arrival:IsA("BasePart") and gate and gate:IsA("BasePart")) then
            if world.Available then warn("Missing island markers for "..world.Name) end
            continue
        end
        local half=region.Size*.5
        local bounds={ReferenceFrame=region.CFrame,MinX=-half.X,MaxX=half.X,MinZ=-half.Z,MaxZ=half.Z,
            HalfWidthSlope=region:GetAttribute("HalfWidthSlope"),WidthAtCenter=region:GetAttribute("WidthAtCenter")}
        if not inBounds(arrival.Position,bounds) then warn("Arrival outside "..world.Name) continue end
        if not world.Weights then
            world.Weights={}
            for key,pet in pairs(pets) do if pet.WorldId==id then world.Weights[key]=1 end end
        end
        local eligible=false
        for key,weight in pairs(world.Weights) do
            if weight>0 and pets[key] and pets[key].WorldId==id then eligible=true break end
        end
        if not eligible then warn("Missing pet roster for "..world.Name) continue end
        world.Bounds=bounds
        island:SetAttribute("WorldId",id)
        workspace:SetAttribute("IslandGate"..id,gate.CFrame)
    end
]====])
swap("ServerBootstrap",[====[    for id in require(game.ReplicatedStorage.PetHunters.Config.WorldConfig) do profile.UnlockedWorlds[tostring(id)]=true end]====],[====[    for id,world in ipairs(require(game.ReplicatedStorage.PetHunters.Config.WorldConfig)) do
        if world.Available and world.Bounds and world.Price==0 then profile.UnlockedWorlds[tostring(id)]=true end
    end]====])
swap("CaptureMath",[====[position.Z * bounds.HalfWidthSlope]====],[====[(bounds.WidthAtCenter or 0) + position.Z * bounds.HalfWidthSlope]====])
swap("BiomeSpawnGround",[====[local map=workspace.PetHuntersMap
local worlds=require(game.ReplicatedStorage.PetHunters.Config.WorldConfig)
local floors={}
local points=Instance.new("Folder")
points.Name="BiomeSpawnPoints"
points.Parent=map
local scenery={map.Worlds.WhisperingForest}
for _,n in {"11 Snowy Mountain","21 Snowy Mountain Frontier","12 Desert Canyon","22 Desert Canyon Frontier","13 Volcanic Realm","23 Volcanic Realm Frontier","14 Underwater Reef","24 Underwater Reef Landmarks","15 Mushroom Swamp","25 Mushroom Swamp Frontier"} do
 local f=workspace:FindFirstChild(n)
 if f then table.insert(scenery,f) end
end
for _,g in scenery do
 for _,p in g:GetDescendants() do
  if p:IsA("BasePart") and (p.Name=="Biomes surface" or p.Name=="Frontier surface" or p.Name=="Ocean seafloor" or p.Name=="Water basin" or p.Name=="Frontier basin surface" or p.Name:match("^Compacted snow")) then table.insert(floors,p) end
 end
end
local mathUtil=require(game.ReplicatedStorage.PetHunters.CaptureMath)
local counts={}
for id,w in worlds do
 counts[id]=0
 local f=map.Worlds:FindFirstChild(w.InstanceName)
 if not f then f=Instance.new("Folder") f.Name=w.InstanceName f.Parent=map.Worlds end
 if not f:FindFirstChild("Arrival") then local p=Instance.new("Part") p.Name="Arrival" p.Size=Vector3.one p.Transparency=1 p.Anchored=true p.CanCollide=false p.CFrame=w.Bounds.ReferenceFrame*CFrame.new(0,4,150) p.Parent=f end
end
local locations={}
for _,tile in floors do
 local pos=tile.Position+Vector3.yAxis*(tile.Size.Y/2+2)
 for id,w in worlds do if mathUtil.InBounds(pos,w.Bounds) then
 local ok=true for _,v in locations do if (v-pos).Magnitude<24 then ok=false break end end
 if ok then local p=Instance.new("Part") p.Name="Biome"..id.."Site"..counts[id] p.Size=Vector3.one p.Transparency=1 p.CanCollide=false p.CanQuery=false p.Anchored=true p.Position=pos p:SetAttribute("WorldId",id) p:SetAttribute("WanderRadius",7) p.Parent=points counts[id]+=1 table.insert(locations,pos) end break end end
end
return {Floors=floors,Points=points,Scenery=scenery}
]====],[====[-- Each world owns its floors and optional custom spawn surfaces.
local map=workspace.PetHuntersMap
local shared=game.ReplicatedStorage.PetHunters
local worlds=require(shared.Config.WorldConfig)
local mathUtil=require(shared.CaptureMath)
local floors,scenery={},{}
local points=Instance.new("Folder")
points.Name="BiomeSpawnPoints"
points.Parent=map
local floorNames={
    ["Biomes surface"]=true,["Frontier surface"]=true,["Ocean seafloor"]=true,
    ["Water basin"]=true,["Frontier basin surface"]=true,["Ocean entrance sand"]=true,
    ["Level woodland earth"]=true,
}
for id,w in ipairs(worlds) do
    local model=map.Worlds:FindFirstChild(w.InstanceName)
    if not (model and w.Available and w.Bounds) then continue end
    table.insert(scenery,model)
    local cells={}
    local count=0
    for _,tile in model:GetDescendants() do
        if not tile:IsA("BasePart") or not tile.CanQuery then continue end
        local tagged=tile:GetAttribute("SpawnFloor")
        if tagged==false or not (tagged or floorNames[tile.Name] or tile.Name:match("^Compacted snow")) then continue end
        table.insert(floors,tile)
        local nx,nz=math.max(1,math.floor(tile.Size.X/32)),math.max(1,math.floor(tile.Size.Z/32))
        for x=1,nx do
            for z=1,nz do
                local pos=tile.CFrame:PointToWorldSpace(Vector3.new(((x-.5)/nx-.5)*tile.Size.X,tile.Size.Y/2,((z-.5)/nz-.5)*tile.Size.Z))+Vector3.yAxis*2
                if not mathUtil.InBounds(pos,w.Bounds) or (pos-model.Arrival.Position).Magnitude<14 then continue end
                local ix,iz=math.floor(pos.X/24),math.floor(pos.Z/24)
                local ok=true
                for i=ix-1,ix+1 do
                    for j=iz-1,iz+1 do
                        local other=cells[i..":"..j]
                        if other and (other-pos).Magnitude<24 then ok=false end
                    end
                end
                if not ok then continue end
                cells[ix..":"..iz]=pos
                count+=1
                local p=Instance.new("Part")
                p.Name="Biome"..id.."Site"..count
                p.Size=Vector3.one p.Transparency=1 p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Anchored=true
                p.Position=pos p:SetAttribute("WorldId",id) p:SetAttribute("WanderRadius",7) p.Parent=points
            end
        end
    end
    if count==0 then w.Bounds=nil warn("No spawn floors for "..w.Name) end
end
return {Floors=floors,Points=points,Scenery=scenery}]====])
swap("ProgressionService",[====[for id=1,5 do local config=Worlds[id]]====],[====[for id,config in ipairs(Worlds) do]====])
swap("WorldService",[====[function Service:Travel(player: Player,id: any)
    if not validId(id) then return false,"Invalid world" end
    local profile=Data:Get(player)
    if not profile or not livingRoot(player) then return false,"Wait until you respawn" end
    if not self:IsReady(id) then return false,"This world is not available yet" end
    if not profile.UnlockedWorlds[tostring(id)] then return false,"Unlock this world first" end
    if os.clock()-(lastTravel[player] or -math.huge)<Config.TravelCooldown then return false,"Gateway is recharging" end
    local arrival=self:GetArrival(id)
    lastTravel[player]=os.clock()
    Training:SetActive(player,false); Inventory:Close(player); Inventory:Publish(player)
    player.Character:PivotTo(arrival.CFrame+Vector3.new(0,3,0))
    player:SetAttribute("CurrentWorldId",id)
    return true,"Arrived in "..Worlds[id].Name
end
]====],[====[-- The player may respawn, change menus, or leave during streaming.
local pending={}
local function transfer(player,destination,worldId,origin,limit)
    local root=livingRoot(player)
    if not root or (root.Position-origin).Magnitude>limit then return false,"Move closer to the portal" end
    if pending[player] or os.clock()-(lastTravel[player] or -math.huge)<Config.TravelCooldown then return false,"Gateway is recharging" end
    pending[player]=true
    if workspace.StreamingEnabled then
        pcall(function() player:RequestStreamAroundAsync(destination.Position,4) end)
    end
    pending[player]=nil
    if not Data:Get(player) or root~=livingRoot(player) or (root.Position-origin).Magnitude>limit then return false,"Travel cancelled" end
    lastTravel[player]=os.clock()
    Training:SetActive(player,false)
    Inventory:Close(player)
    Inventory:Publish(player)
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
    player.Character:PivotTo(destination)
    player:SetAttribute("CurrentWorldId",worldId)
    return true,""
end
function Service:Travel(player: Player,id: any)
    if not validId(id) then return false,"Invalid world" end
    local profile=Data:Get(player)
    if not profile or not livingRoot(player) then return false,"Wait until you respawn" end
    if not self:IsReady(id) then return false,"This world is not available yet" end
    if not profile.UnlockedWorlds[tostring(id)] then return false,"Unlock this world first" end
    local arrival=self:GetArrival(id)
    if not arrival then return false,"Missing destination" end
    local ok,reason=transfer(player,arrival.CFrame+Vector3.new(0,3,0),id,workspace.PetHuntersMap.Portals.WorldTerminal.Position,Config.ShopRange)
    if not ok then return false,reason end
    return true,"Arrived in "..Worlds[id].Name
end
local returns={}
local function bindReturns()
    local map=workspace.PetHuntersMap
    local center=map.Portals.WorldTerminal.Position
    for id,world in ipairs(Worlds) do
        if not Service:IsReady(id) then continue end
        local gate=map.Worlds[world.InstanceName].ReturnGate
        local prompt=gate:FindFirstChildOfClass("ProximityPrompt") or Instance.new("ProximityPrompt")
        prompt.Name="ReturnToPlaza"
        prompt.ObjectText=world.Name
        prompt.ActionText="Return to Plaza"
        prompt.RequiresLineOfSight=false
        prompt.MaxActivationDistance=13
        prompt.Enabled=true
        prompt.Parent=gate
        table.insert(returns,prompt.Triggered:Connect(function(player)
            local profile=Data:Get(player)
            if not profile or not profile.UnlockedWorlds[tostring(id)] then return end
            local target=center+Vector3.new(0,0,9)
            local ok,msg=transfer(player,CFrame.lookAt(target,center),0,gate.Position,15)
            if not ok then Service.Changed:Fire(player,msg) end
        end))
    end
end
]====])
swap("WorldService",[====[    local elapsed=0]====],[====[    bindReturns()
    local elapsed=0]====])
swap("WorldService",[====[            local current=0]====],[====[            if root.Position.Y < workspace.PetHuntersMap.Portals.WorldTerminal.Position.Y-170 and player.RespawnLocation then
                root.AssemblyLinearVelocity=Vector3.zero
                root.AssemblyAngularVelocity=Vector3.zero
                player.Character:PivotTo(player.RespawnLocation.CFrame+Vector3.new(0,4,0))
            end
            local current=0]====])
swap("WorldService",[====[    table.clear(lastTravel)]====],[====[    for _,c in returns do c:Disconnect() end
    table.clear(returns)
    table.clear(pending)
    table.clear(lastTravel)]====])
swap("SnowyMountainWeather",[====[local entrance = Vector3.new(3718, 779, 1071)
local across = Vector3.new(0.8660254, 0, 0.5)
local inland = Vector3.new(0.5, 0, -0.8660254)

]====],[====[-- Aurora artwork is camera-relative. The weather zone below uses the island's actual transform.
local skyAcross = Vector3.xAxis
local skyInland = -Vector3.zAxis
]====])
swap("SnowyMountainWeather",[====[  local delta = root.Position - entrance]====],[====[  local gate=workspace:GetAttribute("IslandGate2")
  local entrance=if gate then gate.Position else Vector3.new(0,-10000,0)
  local across=if gate then gate.RightVector else Vector3.xAxis
  local inland=if gate then gate.ZVector else Vector3.zAxis
  local delta = root.Position - entrance]====])
swap("SnowyMountainWeather",[====[(inland*math.cos(angle)+across*math.sin(angle))]====],[====[(skyInland*math.cos(angle)+skyAcross*math.sin(angle))]====])
swap("SnowyMountainWeather",[====[(low+height)+across*21]====],[====[(low+height)+skyAcross*21]====])
swap("InventoryService",[====[        player.Character:PivotTo(player.RespawnLocation.CFrame+Vector3.new(0,4,0))]====],[====[        local character,spawn=player.Character,player.RespawnLocation
        if workspace.StreamingEnabled then pcall(function() player:RequestStreamAroundAsync(spawn.Position,4) end) end
        if player.Character~=character or not alive(player) or player.RespawnLocation~=spawn then return false,"Return cancelled" end
        local root=character:FindFirstChild("HumanoidRootPart")
        if root then root.AssemblyLinearVelocity=Vector3.zero; root.AssemblyAngularVelocity=Vector3.zero end
        character:PivotTo(spawn.CFrame+Vector3.new(0,4,0))]====])
swap("SpawnService",[====[    local candidates={}]====],[====[    local byWorld={}
    for _,record in pairs(records) do byWorld[record.WorldId]=(byWorld[record.WorldId] or 0)+1 end
    local candidates={}]====])
swap("SpawnService",[====[    table.sort(candidates,function(a,b)return(counts[a.Name]or 0)<(counts[b.Name]or 0)end)]====],[====[    -- Keep the existing population budget. Prefer islands with fewer active pets.
    local priority={}
    for _,p in candidates do priority[p]=(byWorld[p:GetAttribute("WorldId")] or 0)*(Economy.WildPopulation+1)+(counts[p.Name] or 0) end
    table.sort(candidates,function(a,b)return priority[a]<priority[b] end)]====])
swap("SpawnService",[====[    local hit = workspace:Raycast(Vector3.new(position.X, floorRayTop, position.Z), Vector3.new(0, -300, 0), floorParams)]====],[====[    local hit = workspace:Raycast(position+Vector3.yAxis*120, Vector3.new(0,-260,0), floorParams)]====])
swap("SpawnService",[====[local floorRayTop = 20
]====],[====[]====])
swap("SpawnService",[====[    floorRayTop=950
]====],[====[]====])
swap("RealityRadarController",[====[    local map = workspace:FindFirstChild("PetHuntersMap")
    local worlds = map and map:FindFirstChild("Worlds")
    local forest = worlds and worlds:FindFirstChild("WhisperingForest")
    local arrival = forest and forest:FindFirstChild("Arrival")
    if arrival and arrival:IsA("BasePart") then
        place("ForestGate", arrival.Position - root.Position, "F", Color3.fromRGB(133,239,205), true)
    end
]====],[====[    local id=player:GetAttribute("CurrentWorldId") or 0
    local gate=workspace:GetAttribute("IslandGate"..id)
    local map=workspace:FindFirstChild("PetHuntersMap")
    local portals=map and map:FindFirstChild("Portals")
    local hub=portals and portals:FindFirstChild("WorldTerminal")
    local destination=if gate then gate.Position elseif hub and hub:IsA("BasePart") then hub.Position else nil
    if destination then
        place("Portal",destination-root.Position,"P",Color3.fromRGB(133,239,205),true)
    end
]====])
swap("RealityRadarController",[====[H home / F forest]====],[====[H home / P portal]====])
local count=0
for obj,s in changes do local f,err=loadstring(s) assert(f,obj.Name.." "..tostring(err)) count+=1 end
if not apply then return "Compiled "..count end
assert(game.PlaceId==135254592668471 and workspace.SkyHarbor and not game:GetService("RunService"):IsRunning())
local backup=Instance.new("Folder")
backup.Name="IslandScripts_"..os.time()
for obj in changes do
 local old=Instance.new("ModuleScript") old.Name=obj.Name old.Source=obj.Source old:SetAttribute("Original",obj:GetFullName()) old.Parent=backup
end
backup.Parent=game.ServerStorage
for obj,s in changes do
 game:GetService("ScriptEditorService"):UpdateSourceAsync(obj,function(current) assert(current==backup[obj.Name].Source,obj.Name) return s end)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Catalog-driven island travel and hunting")
return backup.Name
