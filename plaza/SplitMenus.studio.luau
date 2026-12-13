local apply=false
local scripts={} for _,root in {game.ServerScriptService,game.ServerStorage.PetHunters,game.ReplicatedStorage.PetHunters,game.StarterPlayer.StarterPlayerScripts} do for _,s in root:GetDescendants() do if s:IsA("LuaSourceContainer") then scripts[s.Name]=s end end end 
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local changes={}
local function swap(name,from,to,count)
    local target=assert(scripts[name],name)
    local src=changes[target] or target.Source
    local index=1
    for _=1,count do
        local i,j=src:find(from,index,true)
        assert(i,name.." missing "..from)
        src=src:sub(1,i-1)..to..src:sub(j+1)
        index=i+#to
    end
    assert(not src:find(from,index,true),name.." repeated "..from)
    changes[target]=src
end
swap("ProgressionView",[===[local categories={"Equipment","Backpacks","Goggles","Training","Lab","Worlds"}]===],[===[local shopTabs={"Equipment","Backpacks","Goggles"}
local worldTabs={"Worlds","Training","Lab"}]===],1)
swap("ProgressionView",[===[function View.new(send)]===],[===[function View.new(send,isWorld,sharedGui)
    local categories=if isWorld then worldTabs else shopTabs]===],1)
swap("ProgressionView",[===[Category="Equipment",Data=nil]===],[===[Category=categories[1],Tone=if isWorld then "Blue" else "Purple",Data=nil]===],1)
swap("ProgressionView",[===[local gui=Instance.new("ScreenGui")]===],[===[local gui=sharedGui or Instance.new("ScreenGui")]===],1)
swap("ProgressionView",[===[local shade=Instance.new("Frame");]===],[===[local shade=Instance.new("Frame"); self.Layer=shade; shade.Name=if isWorld then "WorldMenu" else "ShopMenu"; shade.Visible=false;]===],1)
swap("ProgressionView",[===[Theme.Header(panel,57,"Purple","ShopIcon")]===],[===[Theme.Header(panel,57,self.Tone,if isWorld then nil else "ShopIcon")
    if isWorld then
        local ring=label(panel,"Portal","◎",UDim2.fromOffset(7,0),UDim2.fromOffset(40,52),39)
        ring.TextXAlignment=Enum.TextXAlignment.Center
        ring.ZIndex=3
    end]===],1)
swap("ProgressionView",[===["Title","UPGRADES"]===],[===["Title",if isWorld then "WORLDS" else "SHOP"]===],1)
swap("ProgressionView",[===[then "Plot" elseif]===],[===[then "Plots" elseif]===],1)
swap("ProgressionView",[===[self.Category=category; self.Content]===],[===[self.Category=category; self.Message.Text=""; self.Content]===],1)
swap("ProgressionView",[===[self.Close.NextSelectionDown=self.Tabs.Equipment]===],[===[self.Close.NextSelectionDown=self.Tabs[categories[1]]]===],1)
swap("ProgressionView",[===[then "Purple" else "Neutral"]===],[===[then self.Tone else "Neutral"]===],1)
swap("ProgressionView",[===[s while active on the pad]===],[===[s near the Worlds portal]===],1)
swap("ProgressionView",[===[Stand on the training pad near the hub to start.]===],[===[Stay near the Worlds portal to train.]===],1)
swap("ProgressionView",[===[cash. Hold your plot upgrade button.]===],[===[cash. Buy here or at your plot sign.]===],1)
swap("ProgressionView",[===[self.Data=packet; self.Open=packet.Open; self.Gui.Enabled=packet.Open]===],[===[self.Data=packet; self.Open=packet.Open; self.Layer.Visible=packet.Open; self.Gui.Enabled=packet.Open]===],1)
swap("ProgressionView",[===[not selected:IsDescendantOf(self.Gui)]===],[===[not selected:IsDescendantOf(self.Layer)]===],1)
swap("ProgressionView",[===[    self.Gui:Destroy()]===],[===[    self.Layer:Destroy()]===],1)
swap("ProgressionController",[===[self.View=View.new(function(action,payload) self:Send(action,payload) end)]===],[===[local function send(action,payload) self:Send(action,payload) end
    -- Keep the common visibility signal used by the other HUD controllers.
    self.ShopView=View.new(send,false,nil)
    self.WorldView=View.new(send,true,self.ShopView.Gui)
    self.View=self.ShopView]===],1)
swap("ProgressionController",[===[self:Send(if self.Open then "Close" else "Open",{Category=self.View.Category})]===],[===[self:Send(if self.Open and self.View==self.ShopView then "Close" else "Open",{Category="Equipment"})]===],1)
swap("ProgressionController",[===[self.Open=false; self.View.Open=false; self.View.Gui.Enabled=false]===],[===[self.Open=false; self.View.Open=false; self.View.Layer.Visible=false; self.View.Gui.Enabled=false]===],1)
swap("ProgressionController",[===[        self.View:Apply(packet);]===],[===[        local nextView=if packet.Menu=="Worlds" then self.WorldView else self.ShopView
        if self.Open and self.View~=nextView then
            self.View.Open=false
            self.View.Layer.Visible=false
            if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(self.View.Gui) then GuiService.SelectedObject=nil end
            self.View=nextView
            wasOpen=false
        end
        self.View:Apply(packet);]===],1)
swap("ProgressionController",[===[    self.View:Destroy()]===],[===[    self.ShopView:Destroy()
    self.WorldView:Destroy()
    self.View.Gui:Destroy()]===],1)
swap("ProgressionService",[===[Kind="Progression",Revision=]===],[===[Kind="Progression",Menu=state.Menu or "Shop",Revision=]===],1)
swap("ProgressionService",[===[Invalid upgrade category]===],[===[Invalid menu category]===],1)
swap("ProgressionService",[===[    state.Open=true; state.Revision+=1]===],[===[    state.Menu=if category=="Equipment" then "Shop" else "Worlds"
    state.Open=true; state.Revision+=1]===],1)
swap("ProgressionService",[===[Open the upgrades menu first]===],[===[Open the menu first]===],1)
swap("ProgressionService",[===[    local ok,message=false,"Invalid action"]===],[===[    local gearAction=action=="BuyGear" or action=="EquipGear"
    if gearAction~=(state.Menu=="Shop") then return false,"Open the matching menu first" end
    local ok,message=false,"Invalid action"]===],1)
swap("UIController",[===[UPGRADE SHOP]===],[===[SHOP]===],4)
swap("SellShopController",[===["Title", 23, "Sell Pets"]===],[===["Title", 23, "SELL"]===],1)
swap("SellShopService",[===[Return to the Sell Shop to sell pets.]===],[===[Return to the Sell counter to sell pets.]===],1)
swap("EquipmentService",[===[Visit the equipment counter to buy gear]===],[===[Visit the Shop to buy gear]===],1)
swap("ExpansionService",[===[local upgrade=workspace.PetHuntersMap.TrainingStations:FindFirstChild("UpgradeCounter")]===],[===[local upgrade=workspace.PetHuntersMap.Portals:FindFirstChild("WorldTerminal")]===],1)
swap("ExpansionService",[===[Visit your own plot expansion terminal]===],[===[Visit the Worlds portal or your plot sign]===],1)
swap("TrainingService",[===[Stand on the power training pad in Normal Mode]===],[===[Stand near the Worlds portal in Normal Mode]===],1)

for obj,src in changes do
    local f,e=loadstring(src)
    assert(f,obj.Name.." "..tostring(e))
end
local L=workspace.Lobby
local T=workspace.TrainingStations
local W=workspace.Portals.WorldTerminal
local sign=T.UpgradeStall.Nameplate
local front,back=sign.SignFront.Title,sign.SignBack.Title
local shop=L.EquipmentCounter.EquipmentShopPrompt
local legacy=T.UpgradeCounter.PlotUpgradeShopPrompt
local sell=L.PlazaCommerce.PetSellStall.ShopCounter.SellPetsPrompt
local pad=T.TrainingPad
local ornaments={}
for _,v in L.WorldsPlaza:GetChildren() do
    if v.Name=="Training zone" or v.Name=="Training surface" or v.Name=="Weight" or v.Name=="Bar" then table.insert(ornaments,v) end
end
assert(#ornaments==5 and W.WorldTravelPrompt.Enabled)
if not apply then return "All replacements compiled" end
local backup=Instance.new("Folder")
backup.Name="BeforeMenuSplit_"..os.time()
for obj,src in changes do
    local copy=Instance.new("ModuleScript")
    copy.Name=obj.Name copy.Source=obj.Source copy:SetAttribute("Path",obj:GetFullName()) copy.Parent=backup
end
for _,obj in {L.EquipmentCounter,T.UpgradeCounter,sign,sell,pad,unpack(ornaments)} do obj:Clone().Parent=backup end
backup.Parent=game.ServerStorage
local editor=game:GetService("ScriptEditorService")
for obj,src in changes do
    local original=obj.Source
    editor:UpdateSourceAsync(obj,function(current) assert(current==original,obj.Name) return src end)
end
front.Text="SHOP" back.Text="SHOP"
front.Parent.CanvasSize=Vector2.new(325,118) back.Parent.CanvasSize=Vector2.new(325,118)
shop.ObjectText="Shop" shop.ActionText="Browse"
legacy.ObjectText="Plots" legacy.ActionText="Manage" legacy.Enabled=false
sell.ObjectText="Sell" sell.ActionText="Open"
local threshold=W.CFrame*CFrame.new(0,-3.39,0)
for _,p in ornaments do
    local offset=pad.CFrame:ToObjectSpace(p.CFrame)
    p.CFrame=threshold*CFrame.new(0,0,10)*offset
    local opposite=p:Clone()
    opposite.CFrame=threshold*CFrame.Angles(0,math.pi,0)*CFrame.new(0,0,10)*offset
    opposite.Parent=p.Parent
end
pad.CFrame=threshold
game:GetService("ChangeHistoryService"):SetWaypoint("Split Worlds and Shop and rename Sell")
return backup.Name
