local apply=false
local t={} local a={} for _,x in game.ServerStorage:GetChildren() do if x:FindFirstChild("UIverseTopDonators") then for _,p in x.UIverseTopDonators:GetDescendants() do if p:IsA("LuaSourceContainer") then a[p.Name]=p end end end end local kit=a.Config.Parent local board=workspace:FindFirstChild("TopDonorsDisplay",true) 
local configSrc=[==[-- Donation amounts are base prices. Roblox supplies the local price and receipt amount.
return {
 Tiers={
  {ProductId=3745598889, Robux=1, Effect=5, Rank="F", Name="Tiny Tip"},
  {ProductId=3745599032, Robux=5, Effect=5, Rank="E", Name="Small Tip"},
  {ProductId=3745599209, Robux=10, Effect=10, Rank="D", Name="Snack Time"},
  {ProductId=3745599371, Robux=15, Effect=15, Rank="C", Name="Coffee Time"},
  {ProductId=3745599478, Robux=50, Effect=50, Rank="B", Name="Pizza Party"},
  {ProductId=3745599603, Robux=100, Effect=100, Rank="A", Name="Super Fan"},
  {ProductId=3745599978, Robux=500, Effect=500, Rank="S", Name="Hero"},
  {ProductId=3745600180, Robux=1000, Effect=1000, Rank="SS", Name="Legendary"},
  {ProductId=3745600312, Robux=10000, Effect=10000, Rank="SSS", Name="Mythic"},
 },
RankColors = {
        F = Color3.fromRGB(150,160,175),
		E = Color3.fromRGB(150, 160, 175),
		D = Color3.fromRGB(110, 220, 140),
		C = Color3.fromRGB(80, 190, 255),
		B = Color3.fromRGB(150, 120, 255),
		A = Color3.fromRGB(255, 200, 70),
		S = Color3.fromRGB(255, 120, 60),
		SS = Color3.fromRGB(255, 70, 110),
		SSS = Color3.fromRGB(255, 60, 220),
	},

	Accent = Color3.fromRGB(80, 190, 255), -- the "System" blue
}
]==]
assert(loadstring(configSrc))
local receiptSrc=[==[-- A single per-donor UpdateAsync records both the receipt and its contribution.
-- An ordered index mirrors absolute totals, so retrying a partial write is safe.
return function(tiers,ledger,index,announce)
 local products={}
 for _,tier in tiers do
  assert(tier.ProductId>0 and not products[tier.ProductId])
  products[tier.ProductId]=tier
 end
 local retry=Enum.ProductPurchaseDecision.NotProcessedYet
 local granted=Enum.ProductPurchaseDecision.PurchaseGranted
 return function(info)
  local tier=products[info.ProductId]
  local amount=info.CurrencySpent
  if not tier or type(info.PurchaseId)~="string" or info.PurchaseId=="" or type(info.PlayerId)~="number"
   or type(amount)~="number" or amount<=0 or amount%1~=0 then return retry end
  local key=tostring(info.PlayerId)
  local token=info.PurchaseId
  local fresh=false
  local ok,err=pcall(function()
   local result=ledger:UpdateAsync(key,function(old)
    old=old or {total=0,seen={}}
    fresh=not old.seen[token]
    if fresh then
     old.total+=amount
     old.seen[token]=true
    end
    return old
   end)
   assert(result and result.seen[token])
   if fresh then task.defer(announce,info.PlayerId,amount,tier.Effect) end
   local total=index:UpdateAsync(key,function(current)
    return math.max(current or 0,result.total)
   end)
   assert(total>=result.total)
  end)
  if not ok then warn("[Donations] Receipt will retry",err) return retry end
  return granted
 end
end]==]
assert(loadstring(receiptSrc))
local serverSrc=[==[local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local SS=game:GetService("ServerStorage")
local MPS=game:GetService("MarketplaceService")
local Http=game:GetService("HttpService")
local DSS=game:GetService("DataStoreService")
local studio=game:GetService("RunService"):IsStudio()
local folder=RS:WaitForChild("UIverseDonate")
local config=require(folder.Config)
local newHandler=require(script.Parent.DonationReceipts)
local data=RS:WaitForChild("TopDonators")
local cache={}
local function nameOf(id)
 local p=Players:GetPlayerByUserId(id)
 if p then cache[id]=p.Name end
 if cache[id] then return cache[id] end
 local ok,name=pcall(Players.GetNameFromUserIdAsync,Players,id)
 if ok then cache[id]=name end
 return cache[id] or "Player"
end
local function announce(id,amount,effect)
 local name=nameOf(id)
 local event=SS:WaitForChild("DonationWorldFX",5)
 if studio then print("[Donations] Dispatch",effect,amount) end
 if event then event:Fire(id,name,amount,effect) return end
 warn("[Donations] World effects unavailable")
 folder.DonationFX:FireAllClients(id,name,amount,effect)
end
local function memory()
 local store={values={}}
 function store:UpdateAsync(k,f) self.values[k]=f(self.values[k]) return self.values[k] end
 return store
end
local ledger,index
if studio then
 ledger=memory()
 index=memory()
else
 ledger=DSS:GetDataStore("PH_DonorLedger_v1")
 index=DSS:GetOrderedDataStore("PH_DonorTotals_v1")
end
local process=newHandler(config.Tiers,ledger,index,announce)
local dirty=true
local function handle(info)
 if studio then
  print("[Donations] Receipt",info.ProductId,info.CurrencySpent)
  if info.CurrencySpent==nil or info.CurrencySpent==0 then
   for _,tier in config.Tiers do
    if tier.ProductId==info.ProductId then
     info=table.clone(info)
     info.CurrencySpent=tier.Robux
     break
    end
   end
  end
 end
 local result=process(info)
 if result==Enum.ProductPurchaseDecision.PurchaseGranted then dirty=true elseif studio then warn("[Donations] Receipt pending",info.ProductId) end
 return result
end
MPS.ProcessReceipt=handle
if studio then
 -- Studio only. Never expose preview requests or synthetic receipts in live servers.
 local preview=Instance.new("RemoteEvent")
 preview.Name="StudioPreview"
 local nextAllowed={}
 Players.PlayerRemoving:Connect(function(player) nextAllowed[player]=nil end)
 preview.OnServerEvent:Connect(function(player,i)
  if type(i)~="number" or i%1~=0 then return end
  local tier=config.Tiers[i]
  if not tier or os.clock()<(nextAllowed[player] or 0) then return end
  nextAllowed[player]=os.clock()+2
  print("[Donations] Preview",tier.Name)
  handle({PlayerId=player.UserId,ProductId=tier.ProductId,CurrencySpent=tier.Robux,
   PurchaseId="preview-"..Http:GenerateGUID(false)})
 end)
 preview.Parent=folder
end
local function draw()
 local rows={}
 if studio then
  for key,total in index.values do table.insert(rows,{userId=tonumber(key),value=total}) end
 else
  local page=index:GetSortedAsync(false,50)
  for _,entry in page:GetCurrentPage() do table.insert(rows,{userId=tonumber(entry.key),value=entry.value}) end
 end
 table.sort(rows,function(a,b) return a.value>b.value or (a.value==b.value and a.userId<b.userId) end)
 for _,entry in rows do entry.name=nameOf(entry.userId) end
 data.Value=Http:JSONEncode(rows)
end
local nextRefresh=0
while true do
 if dirty or os.clock()>=nextRefresh then
  dirty=false
  local ok,err=pcall(draw)
  if not ok then warn("[Donations] refresh failed",err) end
  nextRefresh=os.clock()+60
 end
 task.wait(if studio then .5 else 5)
end]==]
assert(loadstring(serverSrc))
local clientSrc=[==[-- UIverse | Donate window
-- Opens when a ProximityPrompt with the attribute OpensDonate = true is triggered
-- (the DONATE prompt on the TOP DONATORS board). Each tier buys its Developer Product
-- from ReplicatedStorage.UIverseDonate.Config.
local Players = game:GetService("Players")
local TS = game:GetService("TweenService")
local MPS = game:GetService("MarketplaceService")
local PPS = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local gui = script.Parent
local folder = game:GetService("ReplicatedStorage"):WaitForChild("UIverseDonate")
local Config = require(folder:WaitForChild("Config"))

local dim = gui:WaitForChild("Dim")
local win = gui:WaitForChild("Window")
local header = win:WaitForChild("Header")
local closeBtn = header:WaitForChild("Close")
local toast = gui:WaitForChild("Toast")

local isOpen = false
local activePrompt
local fitScale = 1

local function tween(obj, t, props, style, dir)
	local tw = TS:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function commas(n)
	return (tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

-- keep the window inside small (phone) screens
local function fit()
	local vp = workspace.CurrentCamera.ViewportSize
	fitScale = math.min(1, vp.X * 0.94 / win.Size.X.Offset, vp.Y * 0.88 / win.Size.Y.Offset)
	if isOpen then win.Pop.Scale = fitScale end
	toast.Pop.Scale = math.min(1, vp.X * 0.94 / toast.Size.X.Offset)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
fit()

local previewMode=RunService:IsStudio()
local tiers = {}
for _, b in win.Tiers:GetDescendants() do
	if b:IsA("GuiButton") and b:GetAttribute("Index") then table.insert(tiers, b) end
end
table.sort(tiers, function(a, b) return a:GetAttribute("Index") < b:GetAttribute("Index") end)

local prices={}
local function fetchPrice(i,b)
 if previewMode then
  prices[i]=Config.Tiers[i].Robux
  b.Amount.Value.Text=commas(prices[i])
  return
 end
 prices[i]=nil
 b.Amount.Value.Text="..."
 local ok,info=pcall(MPS.GetProductInfoAsync,MPS,Config.Tiers[i].ProductId,Enum.InfoType.Product)
 if previewMode then return end
 if ok and info.IsForSale and type(info.PriceInRobux)=="number" then
  prices[i]=info.PriceInRobux
  b.Amount.Value.Text=commas(prices[i])
 else
  prices[i]=nil
  b.Amount.Value.Text="--"
 end
end

local function sweep(layer, t)
	local g = layer:FindFirstChild("Shine")
	if not g then return end
	g.Offset = Vector2.new(-1, 0)
	tween(g, t or 0.6, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Sine)
end

local function open()
	if isOpen then return end
	isOpen = true
	dim.Visible = true
	dim.BackgroundTransparency = 1
	tween(dim, 0.25, { BackgroundTransparency = 0.5 })
	win.Visible = true
	win.Pop.Scale = fitScale * 0.6
	tween(win.Pop, 0.35, { Scale = fitScale }, Enum.EasingStyle.Back)
	sweep(header.ShineLayer, 0.8)
	for i, b in tiers do
		task.spawn(fetchPrice,i,b)
		b.Pop.Scale = 0.5
		task.delay(0.04 * i + 0.1, function()
			tween(b.Pop, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		end)
	end
end

local function close()
	if not isOpen then return end
	isOpen = false
	tween(dim, 0.2, { BackgroundTransparency = 1 })
	tween(win.Pop, 0.18, { Scale = fitScale * 0.6 }, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
	if not isOpen then
		win.Visible = false
		dim.Visible = false
	end
end

local toastToken = 0
local function showToast(head, body)
	toastToken += 1
	local token = toastToken
	toast.Bar.Head.Text = head
	toast.Body.Text = body
	toast.Visible = true
	local s = toast.Pop.Scale
	toast.Position = UDim2.new(0.5, 0, 0, 40)
	tween(toast, 0.35, { Position = UDim2.new(0.5, 0, 0, 90) }, Enum.EasingStyle.Back)
	toast.Pop.Scale = s * 0.7
	tween(toast.Pop, 0.35, { Scale = s }, Enum.EasingStyle.Back)
	task.delay(3.5, function()
		if token ~= toastToken then return end
		tween(toast, 0.25, { Position = UDim2.new(0.5, 0, 0, -140) }, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
		if token == toastToken then toast.Visible = false end
	end)
end

local prompting=false
local function buy(i)
 if not isOpen or prompting then return end
 local tier=Config.Tiers[i]
 if not tier or not prices[i] then
  showToast("PRICE UNAVAILABLE","Please reopen the donation window to refresh prices.")
  return
 end
 if previewMode then
  local remote=folder:FindFirstChild("StudioPreview")
  if not remote then showToast("PREVIEW","Donation server is still loading.") return end
  remote:FireServer(i)
  close()
  return
 end
 prompting=true
 local ok=pcall(MPS.PromptProductPurchase,MPS,player,tier.ProductId)
 if not ok then
  prompting=false
  showToast("DONATIONS","Please try again later.")
 end
end
MPS.PromptProductPurchaseFinished:Connect(function(id,product,purchased)
 if id~=player.UserId then return end
 for _,tier in Config.Tiers do
  if tier.ProductId==product then
   prompting=false
   if purchased then close() end
   return
  end
 end
end)

if RunService:IsStudio() then
 local footer=win.Footer
 local toggle=Instance.new("TextButton")
 toggle.Name="PreviewToggle"
 toggle.Size=UDim2.fromScale(1,1)
 toggle.BackgroundTransparency=1
 toggle.Text=""
 toggle.ZIndex=footer.ZIndex+1
 toggle.Parent=footer
 local function label()
  footer.Text=previewMode and "STUDIO PREVIEW  •  Free effects  |  Click for purchase prompts"
   or "STUDIO PURCHASE PROMPTS  |  Click for free previews"
 end
 label()
 toggle.Activated:Connect(function()
  if prompting then return end
  previewMode=not previewMode
  label()
  for i,b in tiers do task.spawn(fetchPrice,i,b) end
 end)
end

-- tiers: grow from the centre, pile bounces + price shines on hover, squash on press
local hovered = {}
for i, b in tiers do
	b.MouseEnter:Connect(function()
		if UIS.TouchEnabled and not UIS.MouseEnabled then return end
		hovered[b] = true
		tween(b.Pop, 0.2, { Scale = 1.03 })
		tween(b.Icon.Pile.Bounce, 0.3, { Scale = 1.15 }, Enum.EasingStyle.Back)
		sweep(b.Price.ShineLayer, 0.5)
	end)
	b.MouseLeave:Connect(function()
		hovered[b] = nil
		tween(b.Pop, 0.2, { Scale = 1 })
		tween(b.Icon.Pile.Bounce, 0.3, { Scale = 1 }, Enum.EasingStyle.Sine)
	end)
	b.MouseButton1Down:Connect(function() tween(b.Pop, 0.1, { Scale = 0.94 }) end)
	b.MouseButton1Up:Connect(function() tween(b.Pop, 0.45, { Scale = 1 }, Enum.EasingStyle.Elastic) end)
	b.Activated:Connect(function() buy(i) end)
end

closeBtn.MouseEnter:Connect(function() tween(closeBtn.Pop, 0.15, { Scale = 1.08 }) end)
closeBtn.MouseLeave:Connect(function() tween(closeBtn.Pop, 0.15, { Scale = 1 }) end)
closeBtn.Activated:Connect(close)
dim.Activated:Connect(close)
UIS.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.Escape then close() end
end)

PPS.PromptTriggered:Connect(function(prompt,who)
 if who and who~=player then return end
	if prompt:GetAttribute("OpensDonate") then
		activePrompt = prompt
		open()
	end
end)
-- walking away closes it
PPS.PromptHidden:Connect(function(prompt)
	if prompt == activePrompt then close() end
end)

-- header shine every few seconds while open
task.spawn(function()
	while true do
		task.wait(3)
		if isOpen then sweep(header.ShineLayer, 0.9) end
	end
end)

-- rays spin behind every pile (faster on the bigger tiers, faster again while hovered).
-- Rotation is sub-pixel smooth; the pile itself only moves with tweens, never per-frame pixel offsets.
local raySpeed = {}
RunService.RenderStepped:Connect(function(dt)
	if not isOpen then return end
	for i, b in tiers do
		local target = (12 + i * 3) * (hovered[b] and 3 or 1)
		raySpeed[b] = (raySpeed[b] or target) + (target - (raySpeed[b] or target)) * math.min(1, dt * 6) -- ease speed changes
		local rays = b.Icon.Rays
		rays.Rotation = (rays.Rotation + dt * raySpeed[b]) % 360
	end
end)

-- gentle breathing glow on every pile (one long looping tween each, no per-frame jitter)
for i, b in tiers do
	local glow = b.Icon.Glow
	TS:Create(glow, TweenInfo.new(1.6 + i * 0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { ImageTransparency = 0.55 }):Play()
end
]==]
assert(loadstring(clientSrc))
local worldSrc=[==[-- UIverse | PLS DONATE-style world donation events (server; everyone sees them)
-- Fired by DonationBoardServer: ServerStorage.DonationWorldFX:Fire(userId, name, robux)
--   every donation  -> a Robux crate parachutes down in front of the board with the donor's avatar, name + amount
--   500+   (S)      -> + Blimp circles the board showing donor + amount on its screens, confetti + Robux
--   1000+  (SS)     -> + Robux NUKE: alarm, launch, dive, explosion flash, night, fireworks, giant "DONATED" sign
--   10000+ (SSS)    -> + STARFALL: portal opens, meteor crashes, impact rays, ground fire, earthquake, night, fireworks
-- Assets (vetted, scripts stripped) live in ServerStorage.DonationFXAssets.
local TS = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local SS = game:GetService("ServerStorage")

local ASSETS = SS:WaitForChild("DonationFXAssets")
local EVENT = SS:FindFirstChild("DonationWorldFX") or Instance.new("BindableEvent")
EVENT.Name = "DonationWorldFX"
EVENT.Parent = SS

local HEAVY = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy)
local ROBUX = "rbxasset://textures/ui/common/robux@3x.png"
local GREEN = Color3.fromRGB(110, 255, 90)
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

local TIER_COLORS = { -- min robux -> canopy colours (matches DonationFX tiers)
	{ 5, Color3.fromRGB(220, 225, 235), Color3.fromRGB(150, 160, 180) },
	{ 10, Color3.fromRGB(120, 255, 140), Color3.fromRGB(30, 180, 70) },
	{ 15, Color3.fromRGB(120, 210, 255), Color3.fromRGB(30, 110, 230) },
	{ 50, Color3.fromRGB(205, 160, 255), Color3.fromRGB(130, 60, 230) },
	{ 100, Color3.fromRGB(255, 235, 120), Color3.fromRGB(255, 175, 0) },
	{ 500, Color3.fromRGB(255, 190, 120), Color3.fromRGB(240, 100, 20) },
	{ 1000, Color3.fromRGB(255, 120, 130), Color3.fromRGB(220, 30, 50) },
	{ 10000, Color3.fromRGB(255, 245, 170), Color3.fromRGB(255, 185, 0) },
}
local function colorsFor(robux)
	local c = TIER_COLORS[1]
	for _, t in TIER_COLORS do if robux >= t[1] then c = t end end
	return c[2], c[3]
end

local function tween(o, t, p, s, d, r, rev)
	local tw = TS:Create(o, TweenInfo.new(t, s or Enum.EasingStyle.Quad, d or Enum.EasingDirection.Out, r or 0, rev or false), p)
	tw:Play()
	return tw
end
local function new(class, props, parent)
	local i = Instance.new(class)
	for k, v in props do i[k] = v end
	if parent then i.Parent = parent end
	return i
end
local function commas(n) return (tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")) end
local function headshot(userId) return "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150" end
local function sound(id, parent, vol, speed)
	local s = new("Sound", { SoundId = "rbxassetid://" .. id, Volume = vol or 1, PlaybackSpeed = speed or 1, RollOffMaxDistance = 1000, RollOffMinDistance = 60 }, parent)
	s:Play()
	Debris:AddItem(s, 30)
	return s
end

-- where things happen: in front of the TOP DONATORS board
local function stage()
	local lb = workspace:FindFirstChild("TopDonorsDisplay", true)
	local screen = lb and lb:FindFirstChild("Screen")
	if not screen then return Vector3.new(0, 0, 0), Vector3.new(0, 0, -1) end
	local f = screen.CFrame.RightVector -- board face
	return Vector3.new(screen.Position.X, screen:GetAttribute("PlazaY"), screen.Position.Z), f
end

-- clean UIverse text (no background): white heavy + black outline (+ optional gradient)
local function bbText(parent, str, size, pos, color, grad)
	local l = new("TextLabel", { BackgroundTransparency = 1, FontFace = HEAVY, Text = str, TextScaled = true, TextColor3 = color or WHITE, Size = size, Position = pos, AnchorPoint = Vector2.new(0.5, 0.5) }, parent)
	new("UIStroke", { Color = BLACK, Thickness = 3, LineJoinMode = Enum.LineJoinMode.Round }, l)
	if grad then new("UIGradient", { Rotation = 90, Color = ColorSequence.new(grad[1], grad[2]) }, l) end
	return l
end

-- donor card shown above things: avatar + name + [R$] amount
local function donorCard(adornee, userId, name, robux, studs, offsetY)
	local bb = new("BillboardGui", { Size = UDim2.fromScale(studs, studs * 0.62), StudsOffset = Vector3.new(0, offsetY or 6, 0), LightInfluence = 0, AlwaysOnTop = false, MaxDistance = 600, Adornee = adornee }, adornee)
	local av = new("ImageLabel", { Image = headshot(userId), BackgroundColor3 = Color3.fromRGB(30, 20, 14), Size = UDim2.fromScale(0.3, 0.48), Position = UDim2.fromScale(0.5, 0.26), AnchorPoint = Vector2.new(0.5, 0.5) }, bb)
	new("UIAspectRatioConstraint", {}, av)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, av)
	new("UIStroke", { Color = BLACK, Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, av)
	bbText(bb, name, UDim2.fromScale(1, 0.2), UDim2.fromScale(0.5, 0.6))
	local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.24), Position = UDim2.fromScale(0.5, 0.86), AnchorPoint = Vector2.new(0.5, 0.5) }, bb)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0.02, 0), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local ic = new("ImageLabel", { Image = ROBUX, ImageColor3 = GREEN, BackgroundTransparency = 1, Size = UDim2.fromScale(0.16, 0.9), LayoutOrder = 1 }, row)
	new("UIAspectRatioConstraint", {}, ic)
	-- label width fits the number so icon + amount stay centred above the box
	local txt = commas(robux)
	local amt = bbText(row, txt, UDim2.fromScale(math.min(0.75, 0.095 * #txt), 1), UDim2.new(), GREEN, { Color3.fromRGB(220, 255, 210), GREEN })
	amt.AnchorPoint = Vector2.zero
	amt.LayoutOrder = 2
	amt.TextXAlignment = Enum.TextXAlignment.Center
	return bb
end

---------------------------------------------------------------- 1) PARACHUTE (every donation)
local function part(props, parent)
	props.Anchored = true
	props.CanCollide = false
	props.CanQuery = false
	props.CanTouch = false
	props.CastShadow = props.CastShadow or false
	return new("Part", props, parent)
end

local function parachute(userId, name, robux, effect)
	local O, f = stage()
	local side = f:Cross(Vector3.yAxis)
	local land = O + f * (20 + math.random() * 6) + side * ((math.random() - 0.5) * 22)
	local cA, cB = colorsFor(effect)
	local model = new("Model", { Name = "DonationParachute" }, workspace)
	-- crate (gold Robux box)
	local crate = part({ Name = "Crate", Size = Vector3.new(3.4, 3.4, 3.4), Color = Color3.fromRGB(255, 196, 40), Material = Enum.Material.SmoothPlastic }, model)
	for _, face in Enum.NormalId:GetEnumItems() do
		local d = new("Decal", { Texture = ROBUX, Color3 = Color3.fromRGB(40, 150, 20), Face = face }, crate)
		d.Transparency = 0.05
	end
	new("SelectionBox", { Adornee = crate, Color3 = BLACK, LineThickness = 0.06, SurfaceTransparency = 1 }, crate)
	local glow = new("PointLight", { Color = cA, Range = 12, Brightness = 2 }, crate)
	-- canopy: dome + stripes
	local canopy = part({ Name = "Canopy", Size = Vector3.new(11, 4, 11), Color = cA, Material = Enum.Material.SmoothPlastic }, model)
	new("SpecialMesh", { MeshType = Enum.MeshType.Sphere, Scale = Vector3.new(1, 1, 1) }, canopy)
	local rim = part({ Name = "Rim", Size = Vector3.new(0.6, 11.2, 11.2), Color = cB, Shape = Enum.PartType.Cylinder }, model)
	-- ropes
	local ropes = {}
	for i = 1, 4 do ropes[i] = part({ Name = "Rope", Size = Vector3.new(0.12, 6, 0.12), Color = Color3.fromRGB(240, 240, 240) }, model) end
	local card = donorCard(crate, userId, name, robux, 12, 6.8)
	model.PrimaryPart = crate

	local function place(cf, sway)
		crate.CFrame = cf
		local top = cf * CFrame.new(0, 7.2, 0) * CFrame.Angles(0, 0, math.rad(sway))
		canopy.CFrame = top
		rim.CFrame = top * CFrame.new(0, -0.6, 0) * CFrame.Angles(0, 0, math.rad(90))
		for i, r in ropes do
			local a = math.rad(45 + 90 * i)
			local p1 = (cf * CFrame.new(math.cos(a) * 1.5, 1.7, math.sin(a) * 1.5)).Position
			local p2 = (top * CFrame.new(math.cos(a) * 4.6, -0.8, math.sin(a) * 4.6)).Position
			r.Size = Vector3.new(0.12, (p2 - p1).Magnitude, 0.12)
			r.CFrame = CFrame.lookAt((p1 + p2) / 2, p2) * CFrame.Angles(math.rad(90), 0, 0)
		end
	end
	-- fall: 80 studs over ~6 s with sway + spin
	local startY, groundY = O.Y + 80, O.Y + 1.7
	local dur = 6
	local t0 = os.clock()
	local conn
	conn = RunService.Heartbeat:Connect(function()
		local k = math.clamp((os.clock() - t0) / dur, 0, 1)
		local e = 1 - (1 - k) ^ 1.6 -- slows down near the ground
		local y = startY + (groundY - startY) * e
		local sway = math.sin(os.clock() * 2.2) * 9 * (1 - k)
		place(CFrame.new(land.X + math.sin(os.clock() * 1.3) * 1.2 * (1 - k), y, land.Z) * CFrame.Angles(0, os.clock() * 0.6, 0), sway)
		if k >= 1 then conn:Disconnect() end
	end)
	task.wait(dur)
	-- landed: canopy collapses, Robux puff
	local puff = new("ParticleEmitter", { Texture = ROBUX, Color = ColorSequence.new(GREEN), Size = NumberSequence.new(1.2, 0), Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(14, 24), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -40, 0), Enabled = false, LightEmission = 0.3 }, crate)
	puff:Emit(40)
	sound(1169806635, crate, 1)
	for _, p in { canopy, rim, table.unpack(ropes) } do
		tween(p, 0.8, { Transparency = 1, CFrame = p.CFrame * CFrame.new(0, -3, 0) })
	end
	task.wait(6)
	card.Enabled = false
	tween(crate, 0.4, { Size = Vector3.new(0.1, 0.1, 0.1), Transparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	tween(glow, 0.4, { Brightness = 0 })
	task.wait(0.5)
	model:Destroy()
end

---------------------------------------------------------------- shared: night + fireworks
local nightLock = 0
local function night(duration)
	nightLock += 1
	local token = nightLock
	local saved = { ClockTime = Lighting.ClockTime, Brightness = Lighting.Brightness }
	tween(Lighting, 1.5, { ClockTime = 0.2, Brightness = 1.2 })
	task.delay(duration, function()
		if token == nightLock then tween(Lighting, 3, saved) end
	end)
end
local function firework(pos, color)
	local p = part({ Size = Vector3.new(0.5, 0.5, 0.5), Transparency = 1, Position = pos - Vector3.new(0, 60, 0) }, workspace)
	local trail = new("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(255, 230, 160)), LightEmission = 1, Size = NumberSequence.new(0.6, 0), Lifetime = NumberRange.new(0.3, 0.6), Rate = 60, Speed = NumberRange.new(1, 2) }, p)
	sound(5801273676, p, 0.4, 1.4)
	tween(p, 1.1, { Position = pos }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out).Completed:Wait()
	trail.Enabled = false
	local burst = new("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(color), LightEmission = 1, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.4), NumberSequenceKeypoint.new(1, 0) }), Lifetime = NumberRange.new(1.2, 1.9), Speed = NumberRange.new(30, 45), SpreadAngle = Vector2.new(180, 180), Drag = 2.2, Acceleration = Vector3.new(0, -10, 0), Enabled = false }, p)
	burst:Emit(140)
	new("PointLight", { Color = color, Range = 60, Brightness = 6 }, p)
	sound(130548883007767, p, 0.8, 0.9 + math.random() * 0.3)
	Debris:AddItem(p, 3)
end
local function fireworkShow(count)
	local O = stage()
	local cols = { Color3.fromRGB(255, 80, 80), Color3.fromRGB(110, 255, 90), Color3.fromRGB(90, 180, 255), Color3.fromRGB(255, 220, 60), Color3.fromRGB(255, 120, 230) }
	for i = 1, count do
		task.delay(i * 0.45, firework, O + Vector3.new(math.random(-70, 70), 70 + math.random(0, 40), math.random(-70, 70)), cols[math.random(1, #cols)])
	end
end

---------------------------------------------------------------- 2) BLIMP (500+)
local bigSign -- defined below (NUKE section)
local function blimp(userId, name, robux)
	local src = ASSETS:FindFirstChild("Blimp")
	if not src then return end
	local m = src:Clone()
	local root = m:FindFirstChild("Blimp") or m:FindFirstChildWhichIsA("BasePart")
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored = false d.CanCollide = false d.CanQuery = false d.CanTouch = false end
		if d:IsA("LinearVelocity") or d:IsA("AlignOrientation") then d:Destroy() end
		if d:IsA("ParticleEmitter") then d.Enabled = true end
	end
	root.Anchored = true
	-- screens: donor + amount
	for _, sg in m:GetDescendants() do
		if sg:IsA("SurfaceGui") then
			-- the green screen image goes BEHIND the donor info
			sg.ZIndexBehavior = Enum.ZIndexBehavior.Global
			sg.LightInfluence = 0
			sg.Brightness = 1.5
			for _, g in sg:GetDescendants() do
				if g:IsA("GuiObject") then g.ZIndex = (g.Parent == sg and g:IsA("ImageLabel")) and 1 or 5 end
			end
			local df = sg:FindFirstChild("DonationFrame")
			if df then
				for _, who in { df:FindFirstChild("Donator"), df:FindFirstChild("BoothOwner") } do
					if who then
						local u = who:FindFirstChild("Username")
						local a = who:FindFirstChild("Avatar")
						if who.Name == "Donator" then
							if u then u.Text = "@" .. name end
							if a then a.Image = headshot(userId) end
						else
							who.Visible = false -- only the donor, no "donated to" profile
						end
					end
				end
				-- right side: big outlined Robux icon + amount, side by side (replaces the kit's overlapping layout)
				local rb = df:FindFirstChild("Robux")
				if rb then
					rb:ClearAllChildren()
					rb.Size = UDim2.fromScale(0.62, 1)
					local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5 }, rb)
					new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 18), SortOrder = Enum.SortOrder.LayoutOrder }, row)
					local ic = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(170, 170), LayoutOrder = 1, ZIndex = 5 }, row)
					new("ImageLabel", { Image = ROBUX, ImageColor3 = BLACK, BackgroundTransparency = 1, Size = UDim2.new(1, 16, 1, 16), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5 }, ic)
					new("ImageLabel", { Image = ROBUX, ImageColor3 = GREEN, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 6 }, ic)
					local t = new("TextLabel", { BackgroundTransparency = 1, FontFace = HEAVY, Text = commas(robux), TextSize = 150, TextColor3 = WHITE, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 170), LayoutOrder = 2, ZIndex = 6 }, row)
					new("UIStroke", { Color = BLACK, Thickness = 10, LineJoinMode = Enum.LineJoinMode.Round }, t)
				end
				-- donor side: bigger name
				local dn = df:FindFirstChild("Donator")
				if dn then
					dn.Size = UDim2.fromScale(0.36, 1)
					local u = dn:FindFirstChild("Username")
					if u then u.TextScaled = true u.Size = UDim2.new(1.3, 0, 0, 80) end
				end
			end
		end
	end
	-- Keep the orbit and the camera above the open area between the two boards.
	local O = stage()
	local board = workspace:FindFirstChild("TopDonorsDisplay", true)
	local money = board and board.Parent:FindFirstChild("TopMoneyLeaderboard")
	if money then
		local delta = money:GetPivot().Position - O
		O += Vector3.new(delta.X, 0, delta.Z) * 0.5
	end
	local r, h = 47, 84
	local t0 = workspace:GetServerTimeNow()
	local life = 13
	m:SetAttribute("ShowCenter", O)
	m:SetAttribute("ShowStart", t0)
	m:SetAttribute("OrbitSpeed", 0.17)
	m:PivotTo(CFrame.new(O + Vector3.new(r, h, 0)))
	m.Parent = workspace
	sound(2103404398, root, 1.5)
	local conn
	conn = RunService.Heartbeat:Connect(function()
		local e = workspace:GetServerTimeNow() - t0
		local a = e * m:GetAttribute("OrbitSpeed")
		local rr = r
		local pos = O + Vector3.new(math.cos(a) * rr, h + math.sin(e * 0.8) * 2, math.sin(a) * rr)
		local ahead = O + Vector3.new(math.cos(a + 0.05) * rr, 0, math.sin(a + 0.05) * rr)
		ahead = Vector3.new(ahead.X, pos.Y, ahead.Z) -- same height: stays perfectly level, no lean
		root.CFrame = CFrame.lookAt(pos, ahead) * CFrame.Angles(0, math.rad(180), 0)
		if e > life then conn:Disconnect() m:Destroy() end
	end)
	fireworkShow(6)
	bigSign(O + Vector3.new(0, 51, 0), name, robux, 12, 25)
end

---------------------------------------------------------------- 3) NUKE (1000+)
function bigSign(pos, name, robux, life, width)
	local anchor = part({ Size = Vector3.new(1, 1, 1), Transparency = 1, Position = pos }, workspace)
	local bb = new("BillboardGui", { Size = UDim2.fromScale(0, 0), LightInfluence = 0, AlwaysOnTop = true, MaxDistance = 2000, Adornee = anchor }, anchor)
	local spin = new("ImageLabel", { Image = "rbxassetid://129600336730909", ImageColor3 = Color3.fromRGB(255, 230, 140), ImageTransparency = 0.25, BackgroundTransparency = 1, Size = UDim2.fromScale(1.6, 1.6), Position = UDim2.fromScale(0.5, 0.45), AnchorPoint = Vector2.new(0.5, 0.5) }, bb)
	new("UIAspectRatioConstraint", {}, spin)
	bbText(bb, name:upper() .. " DONATED", UDim2.fromScale(1, 0.22), UDim2.fromScale(0.5, 0.18), WHITE, { WHITE, Color3.fromRGB(255, 220, 120) })
	local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.38), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5) }, bb)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0.02, 0) }, row)
	local ic = new("ImageLabel", { Image = ROBUX, ImageColor3 = GREEN, BackgroundTransparency = 1, Size = UDim2.fromScale(0.2, 1) }, row)
	new("UIAspectRatioConstraint", {}, ic)
	local atxt = commas(robux)
	local amt = bbText(row, atxt, UDim2.fromScale(math.min(0.75, 0.095 * #atxt), 1), UDim2.new(), GREEN, { Color3.fromRGB(220, 255, 210), GREEN })
	amt.AnchorPoint = Vector2.zero
	amt.TextXAlignment = Enum.TextXAlignment.Left
	bbText(bb, "TO PET HUNTERS", UDim2.fromScale(1, 0.18), UDim2.fromScale(0.5, 0.82), WHITE, { WHITE, Color3.fromRGB(255, 220, 120) })
	tween(bb, 1.4, { Size = UDim2.fromScale(width or 115, (width or 115) * 0.6) }, Enum.EasingStyle.Elastic)
	task.spawn(function()
		while anchor.Parent do spin.Rotation += 1.2 task.wait() end
	end)
	task.delay(life, function()
		tween(bb, 0.8, { Size = UDim2.fromScale(0, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		task.wait(0.9)
		anchor:Destroy()
	end)
end

local function nuke(userId, name, robux)
	local src = ASSETS:FindFirstChild("RobuxNuke")
	if not src then return end
	local O, f = stage()
	local n = src:Clone()
	for _, d in n:GetDescendants() do
		if d:IsA("AlignPosition") or d:IsA("AlignOrientation") or d:IsA("BillboardGui") then d:Destroy() end
		if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then d.Enabled = false end
	end
	n.Anchored = true
	n.CanCollide = false
	local pad = O + f * 60 + Vector3.new(0, n.Size.Y / 2, 0)
	n.CFrame = CFrame.new(pad)
	n.Parent = workspace
	local tp = n.ThrustEmitPoint
	local cp = n.CenterEmitPoint
	local alarm = sound(5156373841, n, 2.5)
	alarm.Looped = true
	local pre = sound(5652831542, n, 2, 0.5)
	tp.SmokeRing.Enabled = true
	night(28)
	task.wait(4)
	-- launch
	alarm:Destroy()
	tp.SmokeRing.Enabled = false
	tp.SmokeLaunch:Emit(60)
	tp.Trail.Enabled = true
	sound(132456187, n, 2)
	sound(2852749304, n, 2)
	local thrust = sound(8175700177, n, 2)
	thrust.Looped = true
	for _, e in { tp.Flame, tp.Flame2, tp.Flame3, tp.Flame4, tp.Flare } do e.Enabled = true end
	tween(n, 3.2, { CFrame = CFrame.new(pad + Vector3.new(0, 300, 0)) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
	-- turn and dive at the board
	sound(5801273676, n, 2)
	local target = O + f * 22 + Vector3.new(0, 2, 0)
	n.CFrame = CFrame.lookAt(target + Vector3.new(0, 260, 30), target) * CFrame.Angles(math.rad(-90), 0, 0)
	tween(n, 2.2, { CFrame = CFrame.lookAt(target + Vector3.new(0, 0, 0), target - Vector3.new(0, 1, 0)) * CFrame.Angles(math.rad(-90), 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
	-- BOOM
	thrust:Destroy()
	pre:Destroy()
	for _, e in { tp.Flame, tp.Flame2, tp.Flame3, tp.Flame4, tp.Flare, tp.Trail } do e.Enabled = false end
	n.Transparency = 1
	sound(7491190247, n, 3)
	sound(1837829140, n, 2)
	for _, e in { cp.Spark1, cp.Spark2, cp.Spark3, cp.SparkleExplosion } do e:Emit(400) end
	for _, e in { cp.Rays1, cp.Rays2, cp.Rays3, cp.RaysBig, cp.SmoothRaysBig, cp.Shockwave, cp.FractalBurst } do e:Emit(6) end
	tp.BigShockwave:Emit(4)
	n.Sparks.Enabled = true
	local cc = new("ColorCorrectionEffect", { Name = "NukeFlash", Brightness = 0.85, TintColor = Color3.fromRGB(255, 240, 200) }, Lighting)
	tween(cc, 4, { Brightness = 0, TintColor = WHITE })
	Debris:AddItem(cc, 4.2)
	local chime = sound(7231519809, n, 1.2)
	local applause = sound(9009370950, n, 1.5)
	local coins = sound(8982092797, n, 1.2)
	bigSign(target + Vector3.new(0, 70, 0), name, robux, 16)
	fireworkShow(14)
	task.wait(18)
	for _, s in { chime, applause, coins } do tween(s, 2, { Volume = 0 }) end
	n.Sparks.Enabled = false
	Debris:AddItem(n, 3)
end

---------------------------------------------------------------- 4) STARFALL (10000+)
local function starfall(userId, name, robux)
	local O, f = stage()
	local impact = O + f * 26 + Vector3.new(0, 0.5, 0)
	local sky = impact + Vector3.new(-40, 260, 120)
	night(34)
	sound(9114219445, workspace, 2) -- earthquake rumble
	-- portal
	local portalSrc = ASSETS:FindFirstChild("Portal")
	local portal
	if portalSrc then
		portal = portalSrc:Clone()
		portal.Anchored = true
		portal.CanCollide = false
		portal.CFrame = CFrame.new(sky)
		portal.Size = Vector3.new(0.001, 1, 0.001)
		portal.Parent = workspace
		tween(portal, 1.6, { Size = Vector3.new(90, 1, 90) }, Enum.EasingStyle.Back)
		for _, d in portal:GetDescendants() do if d:IsA("ParticleEmitter") or d:IsA("Beam") then d.Enabled = true end end
		sound(9069251224, portal, 3)
		sound(1837829231, portal, 3)
		local amb = sound(2162238374, portal, 2)
		amb.Looped = true
	end
	task.wait(3)
	-- meteor
	local mSrc = ASSETS:FindFirstChild("Meteor")
	if mSrc then
		local m = mSrc:Clone()
		m.Anchored = true
		m.CanCollide = false
		m.Size = m.Size * 2.2
		m.CFrame = CFrame.new(sky)
		m.Parent = workspace
		for _, d in m:GetDescendants() do if d:IsA("ParticleEmitter") and d.Name:find("Meteor") then d.Enabled = true end if d:IsA("Trail") then d.Enabled = true end end
		sound(967702503, m, 3)
		tween(m, 2.4, { CFrame = CFrame.new(impact) * CFrame.Angles(math.rad(200), 0, math.rad(90)) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
		sound(967702054, m, 3)
		for _, d in m:GetDescendants() do
			if d:IsA("ParticleEmitter") then
				if d.Name:find("Explosion") or d.Name:find("Debris") then d:Emit(80) end
				if d.Name:find("Meteor") then d.Enabled = false end
			end
		end
		m.Transparency = 1
		Debris:AddItem(m, 5)
	end
	-- impact visuals + ground fire
	local iv = ASSETS:FindFirstChild("ImpactVisuals")
	if iv then
		local v = iv:Clone()
		v.Anchored = true
		v.CanCollide = false
		v.Transparency = 1
		v.CFrame = CFrame.new(impact + Vector3.new(0, 3, 0))
		for _, d in v:GetDescendants() do if d:IsA("BillboardGui") or d:IsA("Sound") then d:Destroy() end end
		v.Parent = workspace
		for _, d in v:GetDescendants() do if d:IsA("ParticleEmitter") then d:Emit(d.Name:find("Spark") and 400 or 8) end end
		Debris:AddItem(v, 8)
	end
	local fa = ASSETS:FindFirstChild("FloorAmbiance")
	if fa then
		local fl = fa:Clone()
		fl.Anchored = true
		fl.CanCollide = false
		fl.Transparency = 1
		fl.Size = Vector3.new(40, 1, 40)
		fl.CFrame = CFrame.new(impact)
		fl.Parent = workspace
		for _, d in fl:GetDescendants() do if d:IsA("ParticleEmitter") then d.Enabled = true end end
		task.delay(16, function() for _, d in fl:GetDescendants() do if d:IsA("ParticleEmitter") then d.Enabled = false end end end)
		Debris:AddItem(fl, 22)
	end
	sound(1837829140, workspace, 3)
	sound(1836918964, workspace, 2)
	local cc = new("ColorCorrectionEffect", { Name = "StarfallFlash", Brightness = 1, TintColor = Color3.fromRGB(255, 230, 170) }, Lighting)
	tween(cc, 5, { Brightness = 0, TintColor = WHITE })
	Debris:AddItem(cc, 5.2)
	local chime = sound(7231519809, workspace, 1.3)
	local applause = sound(9009370950, workspace, 1.6)
	local coins = sound(8982092797, workspace, 1.3)
	bigSign(impact + Vector3.new(0, 80, 0), name, robux, 20)
	fireworkShow(22)
	task.wait(10)
	if portal then
		sound(2162238854, portal, 3)
		tween(portal, 1.5, { Size = Vector3.new(0.001, 0.001, 0.001) })
		Debris:AddItem(portal, 1.6)
	end
	task.wait(10)
	for _, s in { chime, applause, coins } do tween(s, 2, { Volume = 0 }) end
end

---------------------------------------------------------------- queue (big events never overlap)
local broadcast=game:GetService("ReplicatedStorage"):WaitForChild("UIverseDonate"):WaitForChild("DonationFX")
local bigQueue, bigBusy = {}, false
local function runBig()
	if bigBusy then return end
	bigBusy = true
	while #bigQueue > 0 do
		local d = table.remove(bigQueue, 1)
		local ok,err=pcall(function()
		broadcast:FireAllClients(d.userId,d.name,d.robux,d.effect)
		if d.effect >= 10000 then
			starfall(d.userId, d.name, d.robux)
		elseif d.effect >= 1000 then
			nuke(d.userId, d.name, d.robux)
		else
			blimp(d.userId, d.name, d.robux)
			task.wait(13)
		end
		end)
		if not ok then warn("[Donations] Event failed",err) end
	end
	bigBusy = false
end

EVENT.Event:Connect(function(userId, name, robux, effect)
	task.spawn(parachute, userId, name, robux, effect)
	if effect >= 500 then
		table.insert(bigQueue, { userId = userId, name = name, robux = robux, effect = effect })
		task.spawn(runBig)
	else
		broadcast:FireAllClients(userId,name,robux,effect)
	end
end)
]==]
assert(loadstring(worldSrc))
local fxSrc=[==[-- UIverse | Donation effects — every player sees them (PLS DONATE style: bigger donation = bigger show)
-- Server fires ReplicatedStorage.UIverseDonate.DonationFX:FireAllClients(userId, name, robux).
-- 3D: the user's PLS DONATE emitter set on the board's DonateFXPoint plays per tier:
--     recoloured to the tier colour, scaled in size, streamed for longer, bigger tiers add shockwaves.
-- 2D: clean floating text only (no background panels): gradient title + outline + shine, rays on big tiers.
local Players = game:GetService("Players")
local TS = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local folder = game:GetService("ReplicatedStorage"):WaitForChild("UIverseDonate")
local FX = folder:WaitForChild("DonationFX")
local player = Players.LocalPlayer

local ROBUX = "rbxasset://textures/ui/common/robux@3x.png"
local RAYS = "rbxassetid://129600336730909"
local HEAVY = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy)
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local GREEN = Color3.fromRGB(110, 255, 90)

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
-- scale = particle size multiplier, stream = seconds the streaming emitters run, burst = extra shockwaves
-- text: "small" (top line), "mid" (title + line), "big" (huge title, amount, rays, shake)
local TIERS = {
	{ min = 5,     title = "SMALL TIP",          line = "%s tipped %s",           c = { rgb(255, 255, 255), rgb(170, 180, 200) }, sounds = { 1169806635 },                  text = "small", scale = 0.45, stream = 0.35, burst = 0 },
	{ min = 10,    title = "SNACK TIME",         line = "%s donated %s",          c = { rgb(200, 255, 200), rgb(40, 200, 80) },   sounds = { 135483737426662 },             text = "small", scale = 0.55, stream = 0.5,  burst = 0 },
	{ min = 15,    title = "COFFEE FOR THE DEV", line = "%s donated %s",          c = { rgb(200, 240, 255), rgb(40, 140, 255) },  sounds = { 134810204798705 },             text = "mid",   scale = 0.65, stream = 0.7,  burst = 1 },
	{ min = 50,    title = "PIZZA PARTY!",       line = "%s donated %s",          c = { rgb(235, 210, 255), rgb(150, 70, 255) },  sounds = { 2609981431, 134810204798705 }, text = "mid",   scale = 0.8,  stream = 1.0,  burst = 1 },
	{ min = 100,   title = "SUPER FAN!",         line = "%s donated %s",          c = { rgb(255, 250, 200), rgb(255, 190, 0) },   sounds = { 9067124098 },                  text = "mid",   scale = 0.95, stream = 1.4,  burst = 2 },
	{ min = 500,   title = "HERO DONATION!",     line = "%s donated %s",          c = { rgb(255, 225, 190), rgb(255, 110, 20) },  sounds = { 3454671965 },                  text = "big",   scale = 1.15, stream = 2.0,  burst = 2, shake = 0.25 },
	{ min = 1000,  title = "LEGENDARY!",         line = "%s donated %s",          c = { rgb(255, 200, 200), rgb(255, 40, 60) },   sounds = { 3454671965, 130548883007767 }, text = "big",   scale = 1.35, stream = 2.8,  burst = 3, shake = 0.4 },
	{ min = 10000, title = "MYTHIC DONATION!!!", line = "%s donated %s",          c = { rgb(255, 255, 230), rgb(255, 180, 0) },   sounds = { 1842059783, 130548883007767 }, text = "big",   scale = 1.7,  stream = 4.0,  burst = 3, shake = 0.6, mythic = true },
}
local function tierFor(robux)
	local t = TIERS[1]
	for _, x in TIERS do if robux >= x.min then t = x end end
	return t
end

local function tween(o, t, p, s, d, r, rev)
	local tw = TS:Create(o, TweenInfo.new(t, s or Enum.EasingStyle.Quad, d or Enum.EasingDirection.Out, r or 0, rev or false), p)
	tw:Play()
	return tw
end
local function new(class, props, parent)
	local i = Instance.new(class)
	for k, v in props do i[k] = v end
	i.Parent = parent
	return i
end
local function commas(n) return (tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")) end

local gui = new("ScreenGui", { Name = "DonationFXGui", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 40, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))

local function sound(id, vol)
	local s = new("Sound", { SoundId = "rbxassetid://" .. id, Volume = vol or 0.7 }, gui)
	s:Play()
	Debris:AddItem(s, 12)
end

-- text only: gradient fill + thick black outline + a white shine copy that sweeps across
local function label(parent, str, ts, c, z, props)
	local l = new("TextLabel", { BackgroundTransparency = 1, FontFace = HEAVY, Text = str, TextSize = ts, TextColor3 = WHITE, Size = UDim2.fromScale(1, 1), ZIndex = z, RichText = false }, parent)
	for k, v in props or {} do l[k] = v end
	new("UIStroke", { Color = BLACK, Thickness = math.max(3, ts / 8), LineJoinMode = Enum.LineJoinMode.Round }, l)
	if c then new("UIGradient", { Rotation = 90, Color = ColorSequence.new(c[1], c[2]) }, l) end
	local s = l:Clone()
	for _, ch in s:GetChildren() do ch:Destroy() end
	s.ZIndex = z + 1
	-- the shine copy lives INSIDE the label so list layouts don't treat it as another item
	s.Size = UDim2.fromScale(1, 1)
	s.Position = UDim2.new()
	s.AnchorPoint = Vector2.zero
	s.AutomaticSize = Enum.AutomaticSize.None
	s.LayoutOrder = 0
	new("UIStroke", { Color = WHITE, Thickness = math.max(3, ts / 8), LineJoinMode = Enum.LineJoinMode.Round }, s)
	local g = new("UIGradient", { Rotation = 15, Offset = Vector2.new(-1, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1) }) }, s)
	s.Parent = l
	return l, function(t) g.Offset = Vector2.new(-1, 0) tween(g, t or 0.8, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Sine) end, s
end

-- "Name donated [R$] 1,000" line with an outlined Robux icon
local function amountLine(parent, t, name, robux, ts, z)
	local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, ts + 10), AutomaticSize = Enum.AutomaticSize.None, ZIndex = z }, parent)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	label(row, string.format(t.line, name, ""):gsub("%s+$", ""), ts, nil, z, { Size = UDim2.fromOffset(0, ts + 10), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1 })
	local rb = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(ts * 1.05, ts * 1.05), LayoutOrder = 2, ZIndex = z }, row)
	new("ImageLabel", { Image = ROBUX, ImageColor3 = BLACK, BackgroundTransparency = 1, Size = UDim2.new(1, 6, 1, 6), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = z }, rb)
	new("ImageLabel", { Image = ROBUX, ImageColor3 = GREEN, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = z + 1 }, rb)
	label(row, commas(robux), ts, { rgb(220, 255, 210), GREEN }, z, { Size = UDim2.fromOffset(0, ts + 10), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 3 })
	return row
end

local function announce(t, name, robux)
	if t.text == "small" then
		local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(900, 80), Position = UDim2.new(0.5, 0, 0, 95), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 10 }, gui)
		local sc = new("UIScale", { Scale = 0.4 }, holder)
		new("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, holder)
		local _, sweepTitle = label(holder, t.title, 26, t.c, 10, { Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 1 })
		amountLine(holder, t, name, robux, 26, 10).LayoutOrder = 2
		tween(sc, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		task.delay(0.25, sweepTitle)
		task.delay(2.8, function()
			tween(sc, 0.25, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
			holder:Destroy()
		end)
		return 1.2
	end
	local big = t.text == "big"
	local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(1100, big and 220 or 130), Position = UDim2.new(0.5, 0, big and 0.36 or 0, big and 0 or 120), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 10 }, gui)
	local sc = new("UIScale", { Scale = 0.2 }, holder)
	local spin
	if big then
		local rays = new("ImageLabel", { Image = RAYS, ImageColor3 = t.c[2], ImageTransparency = 0.25, BackgroundTransparency = 1, Size = UDim2.fromOffset(720, 720), Position = UDim2.fromScale(0.5, 0.45), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 9 }, holder)
		new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.2), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1) }) }, rays)
		spin = RunService.RenderStepped:Connect(function(dt) rays.Rotation = (rays.Rotation + dt * 35) % 360 end)
	end
	local list = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 10 }, holder)
	new("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, big and 6 or 2) }, list)
	local titleTs = big and (t.mythic and 84 or 74) or 50
	local title, sweepTitle = label(list, t.title, titleTs, t.c, 11, { Size = UDim2.new(1, 0, 0, titleTs + 12), LayoutOrder = 1 })
	amountLine(list, t, name, robux, big and 40 or 30, 11).LayoutOrder = 2
	tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(0.35, sweepTitle)
	task.delay(1.9, sweepTitle)
	if big then
		local ts = new("UIScale", {}, title)
		tween(ts, 0.55, { Scale = 1.07 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
		task.delay(3.4, sweepTitle)
	end
	local stay = big and (t.mythic and 6.5 or 5) or 3.6
	task.delay(stay, function()
		tween(sc, 0.3, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
		if spin then spin:Disconnect() end
		holder:Destroy()
	end)
	return big and (t.mythic and 5.5 or 4.2) or 2.4
end

local function shake(power, dur)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local k = 1 - (os.clock() - t0) / dur
		if k <= 0 then
			hum.CameraOffset = Vector3.zero
			conn:Disconnect()
			return
		end
		hum.CameraOffset = Vector3.new((math.random() - 0.5), (math.random() - 0.5), 0) * power * k
	end)
end

-- camera: small = quick zoom punch, mid = stronger punch, big = cinematic swoop to the board and back
local function fovKick(amount, dur)
	local cam = workspace.CurrentCamera
	local base = cam.FieldOfView
	tween(cam, dur * 0.35, { FieldOfView = base - amount }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out).Completed:Wait()
	tween(cam, dur * 0.65, { FieldOfView = base }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

local cinematic = false
local function atPlaza()
 return (player:GetAttribute("CurrentWorldId") or 0)==0
end
local function cameraMove(t, hold)
 if not atPlaza() then return end
	if t.text == "small" then task.spawn(fovKick, 5, 0.5) return end
	if t.text == "mid" then task.spawn(fovKick, 9, 0.7) return end
	local lb = workspace:FindFirstChild("TopDonorsDisplay", true)
	local screen = lb and lb:FindFirstChild("Screen")
	if not screen or cinematic then task.spawn(fovKick, 12, 0.8) return end
	cinematic = true
	local cam = workspace.CurrentCamera
	local f = screen.CFrame.RightVector -- the board face
	local O = Vector3.new(screen.Position.X, screen:GetAttribute("PlazaY"), screen.Position.Z)
	local look = O + Vector3.new(0, 20, 0)
	local side = f:Cross(Vector3.yAxis)
	local a = CFrame.lookAt(O + f * 52 + side * 10 + Vector3.new(0, 9, 0), look)
	local b = CFrame.lookAt(O + f * 34 - side * 4 + Vector3.new(0, 15, 0), look + Vector3.new(0, 2, 0))
	local from = cam.CFrame
	local fov0 = cam.FieldOfView
	local IN, OUT = 0.7, 0.8
	local total = IN + hold + OUT
	local t0 = os.clock()
	local function ease(x) return x * x * (3 - 2 * x) end
	RunService:BindToRenderStep("DonationCinematic", Enum.RenderPriority.Last.Value, function()
  if not atPlaza() then
   RunService:UnbindFromRenderStep("DonationCinematic")
   cam.FieldOfView=fov0
   cam.CameraType=Enum.CameraType.Custom
   cinematic=false
   return
  end
		local e = os.clock() - t0
		cam.CameraType = Enum.CameraType.Scriptable
		if e < IN then
			cam.CFrame = from:Lerp(a, ease(e / IN))
			cam.FieldOfView = fov0 + (55 - fov0) * ease(e / IN)
		elseif e < IN + hold then
			cam.CFrame = a:Lerp(b, ease((e - IN) / hold)) -- slow push-in while the effect plays
		elseif e < total then
			local k = ease((e - IN - hold) / OUT)
			cam.CFrame = b:Lerp(from, k) -- glide back to exactly where the player's camera was
			cam.FieldOfView = 55 + (fov0 - 55) * k
		else
			RunService:UnbindFromRenderStep("DonationCinematic")
			cam.FieldOfView = fov0
			cam.CameraType = Enum.CameraType.Custom
			cinematic = false
		end
	end)
end

-- the user's PLS DONATE emitter set, played per tier
local point do
	local t0, b = os.clock(), nil
	repeat b = workspace:FindFirstChild("TopDonorsDisplay", true) if not b then task.wait(0.5) end until b or os.clock() - t0 > 30
	point = b and b:WaitForChild("DonateFXPoint", 10)
end
local base = {} -- original look of every emitter, so each tier recolours/rescales from the same start
if point then
	for _, e in point:GetChildren() do
		if e:IsA("ParticleEmitter") then
			base[e] = { size = e.Size, color = e.Color, rate = e:GetAttribute("BaseRate") or e.Rate, stream = e:GetAttribute("Continuous") }
			e.Enabled = false
		end
	end
end
local function scaled(ns, k)
	local kp = {}
	for _, p in ns.Keypoints do table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value * k, p.Envelope * k)) end
	return NumberSequence.new(kp)
end
-- keep the white highlights, swap the yellow for the tier colour
local function recolor(cs, tc)
	local kp = {}
	for _, p in cs.Keypoints do
		local v = p.Value
		local isWhite = v.R > 0.95 and v.G > 0.95 and v.B > 0.95
		table.insert(kp, ColorSequenceKeypoint.new(p.Time, isWhite and (tc[1]) or tc[2]))
	end
	return ColorSequence.new(kp)
end
local BURSTS = { -- emitter name -> { min burst level, count }
	SoftRing = { 1, 1 }, SolidShockwave = { 1, 1 }, Sparks = { 2, 25 }, CrescentShockwave = { 2, 12 },
	RadicalHalo = { 2, 2 }, ScatteredShockwave = { 3, 2 }, SparklesExplosion = { 3, 20 },
}
local playing = 0
local function boardFX(t)
	if not point then return end
	playing += 1
	local token = playing
	for e, b in base do
		e.Size = scaled(b.size, t.scale)
		e.Color = recolor(b.color, t.c)
		local bu = BURSTS[e.Name]
		if bu and t.burst >= bu[1] then e:Emit(math.ceil(bu[2] * (t.mythic and 1.6 or 1))) end
		if b.stream then
			e.Rate = b.rate * math.min(1.6, 0.5 + t.scale * 0.6)
			e.Enabled = true
		end
	end
	task.delay(t.stream, function()
		if token ~= playing then return end -- a newer donation took over
		for e, b in base do if b.stream then e.Enabled = false end end
	end)
end

-- world-event camera (1,000 nuke / 10,000 starfall): sits far away and tracks the action, then glides back
local function eventCam(kind)
 if not atPlaza() then return end
	local lb = workspace:FindFirstChild("TopDonorsDisplay", true)
	local screen = lb and lb:FindFirstChild("Screen")
	if not screen or cinematic then return end
	cinematic = true
	local cam = workspace.CurrentCamera
	local f = screen.CFrame.RightVector
	local side = f:Cross(Vector3.yAxis)
	local O = Vector3.new(screen.Position.X, screen:GetAttribute("PlazaY"), screen.Position.Z)
	local impact = kind == "nuke" and (O + f * 22) or (O + f * 26)
	-- far, wide, slightly low so the sky + ground are both in frame
	local camPos = kind == "nuke" and (O + f * 175 + side * 85 + Vector3.new(0, 35, 0))
		or kind == "blimp" and (O + Vector3.new(0, 60, 0))
		or (O + f * 185 + side * -80 + Vector3.new(0, 40, 0))
	local from, fov0 = cam.CFrame, cam.FieldOfView
	local look = impact + Vector3.new(0, 40, 0)
	local obj, portal, center, started, speed
	if kind == "starfall" then
		portal=workspace:WaitForChild("Portal",4)
		obj=workspace:FindFirstChild("Meteor")
	elseif kind == "blimp" then
		local m = workspace:WaitForChild("Blimp", 4)
		obj = m and m:FindFirstChild("Blimp")
		center = m and m:GetAttribute("ShowCenter")
		started = m and m:GetAttribute("ShowStart")
		speed = m and m:GetAttribute("OrbitSpeed")
		if not (center and started and speed) then cinematic = false return end
		look = center + Vector3.new(0, 60, 0)
	else
		obj = workspace:WaitForChild(kind == "nuke" and "RobuxNuke" or "Meteor", 4)
	end
	
	local t0 = os.clock()
	local doneAt
	local function ease(x) return x * x * (3 - 2 * x) end
	RunService:BindToRenderStep("DonationEventCam", Enum.RenderPriority.Last.Value, function(dt)
  if not atPlaza() then
   RunService:UnbindFromRenderStep("DonationEventCam")
   cam.FieldOfView=fov0
   cam.CameraType=Enum.CameraType.Custom
   cinematic=false
   return
  end
		local e = os.clock() - t0
		-- what to look at
		local target
		if kind == "blimp" then
			-- Match the server orbit without tracking individual replication updates.
			local age = workspace:GetServerTimeNow() - started
			local angle = age * speed
			local radial = Vector3.new(math.cos(angle), 0, math.sin(angle))
			target = center + Vector3.new(0, 60, 0)
			camPos = target - radial * 47
			if age > 10.5 or not (obj and obj.Parent) then doneAt = doneAt or (os.clock() - 6) end
		elseif obj and obj.Parent and obj.Transparency < 1 then
			target = obj.Position
		elseif kind == "starfall" and not (obj and obj.Parent) and portal and portal.Parent and not doneAt then
			target = portal.Position:Lerp(impact, 0.35) -- before the meteor appears: frame portal + ground
			obj = workspace:FindFirstChild("Meteor")
		else
			target = impact + Vector3.new(0, 45, 0) -- explosion + big sign
			doneAt = doneAt or os.clock()
		end
		look = look:Lerp(target, math.min(1, dt * 3.5))
		local intro = ease(math.clamp(e / 1.2, 0, 1))
		local cf = CFrame.lookAt(camPos, look)
		cam.CameraType = Enum.CameraType.Scriptable
		local showFov = kind == "blimp" and 56 or 60
		cam.FieldOfView = fov0 + (showFov - fov0) * intro
		if doneAt and os.clock() - doneAt > 6 then
			local k = ease(math.clamp((os.clock() - doneAt - 6) / 1.2, 0, 1))
			cam.CFrame = cf:Lerp(from, k)
			cam.FieldOfView = showFov + (fov0 - showFov) * k
			if k >= 1 then
				RunService:UnbindFromRenderStep("DonationEventCam")
				cam.FieldOfView = fov0
				cam.CameraType = Enum.CameraType.Custom
				cinematic = false
			end
		else
			cam.CFrame = from:Lerp(cf, intro)
		end
		if e > 30 and not doneAt then doneAt = os.clock() end -- safety
	end)
end

-- queue so donations play one after another
local queue, busy = {}, false
local function run()
	if busy then return end
	busy = true
	while #queue > 0 do
		local d = table.remove(queue, 1)
		local ok,err=pcall(function()
		local t = tierFor(d.effect)
		for i, id in t.sounds do task.delay((i - 1) * 0.25, sound, id, i == 1 and 0.8 or 0.6) end
		local played,why=pcall(boardFX,t)
		if not played then warn("[Donations] Board particles",why) end
		if d.effect >= 500 and d.effect < 1000 then
			-- blimp: the floating world sign is the message; camera follows the blimp from far away
			task.spawn(eventCam, "blimp")
			task.wait(13)
		elseif d.effect >= 1000 then
			-- big world event: the giant 3D sign is the message; camera follows the nuke / meteor from far away
			task.spawn(eventCam, d.effect >= 10000 and "starfall" or "nuke")
			task.wait(d.effect >= 10000 and 18 or 22)
		else
			cameraMove(t, t.mythic and 4.8 or 3.4)
			if t.shake then task.delay(0.7, shake, t.shake, t.mythic and 1.6 or 0.9) end
			task.wait(announce(t, d.name, d.robux))
		end
		end)
		if not ok then warn("[Donations] Playback",err) end
	end
	busy = false
end

FX.OnClientEvent:Connect(function(userId, name, robux, effect)
	if RunService:IsStudio() then print("[Donations] Client FX",effect,robux) end
	table.insert(queue, { userId = userId, name = name, robux = robux, effect = effect })
	task.spawn(run)
end)
]==]
assert(loadstring(fxSrc))
local boardSrc=[==[-- Top Donators board (UI by UIverse) - draws the list and runs the shine
-- Lives in PlayerGui (adorned to the TopDonorsDisplay board Screen) so the 4+ list can scroll.
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local board = script.Parent
local rows = board:WaitForChild("Rows")
local template = rows:WaitForChild("RowTemplate")
local data = game.ReplicatedStorage:WaitForChild("TopDonators")
local MIN_ROWS = 7 -- always show at least ranks 4-10 (empty ones say ---)

if not board.Adornee then
	local lb
	repeat lb = workspace:FindFirstChild("TopDonorsDisplay", true) if not lb then task.wait(0.5) end until lb
	board.Adornee = lb:WaitForChild("Screen")
end

-- full number until it has 6 digits: 99999 -> "99999", 100100 -> "100.1K", 1250000 -> "1.2M"
local function format(n)
	n = math.floor(n)
	local function short(v, suffix)
		v = math.floor(v * 10) / 10
		return (v % 1 == 0 and string.format("%d", v) or string.format("%.1f", v)) .. suffix
	end
	if n >= 1e9 then return short(n / 1e9, "B") end
	if n >= 1e6 then return short(n / 1e6, "M") end
	if n >= 1e5 then return short(n / 1e3, "K") end
	return tostring(n)
end

local function bust(id) return "rbxthumb://type=AvatarBust&id=" .. id .. "&w=420&h=420" end
local function head(id) return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" end

local function drawPodium(rank, entry)
	local face = board.Podium["Rank" .. rank].Face
	local name = entry and entry.name or "---"
	face.NameBox.PlayerName.Text = name
	face.NameBox.TextShine.Text = name
	face.Pill.Amount.Text = entry and format(entry.value) or ""
	face.Pill.Robux.Visible = entry ~= nil
	face.AvatarWindow.Avatar.Image = entry and bust(entry.userId) or ""
end

local function draw()
	local ok, list = pcall(HttpService.JSONDecode, HttpService, data.Value)
	if not ok or type(list) ~= "table" then list = {} end
	for rank = 1, 3 do drawPodium(rank, list[rank]) end

	for _, r in rows:GetChildren() do
		if r ~= template and r:IsA("GuiObject") then r:Destroy() end
	end
	local count = math.max(#list, 3 + MIN_ROWS)
	for rank = 4, count do
		local entry = list[rank]
		local r = template:Clone()
		r.Name = "Rank" .. rank
		r.LayoutOrder = rank
		r.Visible = true
		r.RankNum.Text = tostring(rank)
		r.PlayerName.Text = entry and entry.name or "---"
		r.Amount.Text = entry and format(entry.value) or ""
		r.Robux.Visible = entry ~= nil
		r.Avatar.Image = entry and head(entry.userId) or ""
		r.Parent = rows
	end
end

data.Changed:Connect(draw)
draw()

-- light sweeps (UIGradients named "Shine")
local i = 0
for _, d in board:GetDescendants() do
	if d:IsA("UIGradient") and d.Name == "Shine" then
		i += 1
		d.Offset = Vector2.new(-1.2, 0)
		TweenService:Create(d, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1, false, 2.4 + (i % 4) * 0.35), { Offset = Vector2.new(1.2, 0) }):Play()
	end
end
]==]
assert(loadstring(boardSrc))
local promptSrc=[==[-- UIverse | Proximity Prompt kit
-- Every ProximityPrompt with Style = Custom + attribute UIversePrompt = true gets the UIverse look: stud-tiled wood panel,
-- orange key box, white heavy text with black outlines, a hold bar that fills while you
-- hold the key, pop in / out and a shine on trigger. Keyboard, gamepad and touch (tap it).
-- Optional per prompt: attribute "Accent" (Color3) recolours the key box + hold bar.
local Players = game:GetService("Players")
local PPS = game:GetService("ProximityPromptService")
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local holder = Instance.new("Folder")
holder.Name = "UIversePrompts"
holder.Parent = player:WaitForChild("PlayerGui")

local STUDS = "rbxassetid://6927295847"
local HEAVY = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy)
local BOLD = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
local ORANGE_A, ORANGE_B = Color3.fromRGB(255, 190, 130), Color3.fromRGB(213, 115, 61)
local W, H = 250, 72

local GAMEPAD = {
	[Enum.KeyCode.ButtonA] = "A", [Enum.KeyCode.ButtonB] = "B",
	[Enum.KeyCode.ButtonX] = "X", [Enum.KeyCode.ButtonY] = "Y",
	[Enum.KeyCode.ButtonL1] = "LB", [Enum.KeyCode.ButtonR1] = "RB",
}

local function tween(obj, t, props, style, dir)
	local tw = TS:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function keyText(prompt, inputType)
	if inputType == Enum.ProximityPromptInputType.Gamepad then
		return GAMEPAD[prompt.GamepadKeyCode] or prompt.GamepadKeyCode.Name
	elseif inputType == Enum.ProximityPromptInputType.Touch then
		return "TAP"
	end
	local s = UIS:GetStringForKeyCode(prompt.KeyboardKeyCode)
	return (s ~= "" and s or prompt.KeyboardKeyCode.Name):upper()
end

local function new(class, props, parent)
	local i = Instance.new(class)
	for k, v in props do i[k] = v end
	i.Parent = parent
	return i
end

local function outline(parent, t)
	return new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = t, LineJoinMode = Enum.LineJoinMode.Round }, parent)
end

local function build(prompt, inputType)
	local accent = prompt:GetAttribute("Accent")
	local keyA, keyB = accent or ORANGE_A, accent and accent:Lerp(Color3.new(0, 0, 0), 0.35) or ORANGE_B
	-- sized in studs (not pixels) and depth-tested, so it sits in the world like a sign:
	-- it gets smaller when you zoom out and never floats over everything
	local studsWide = prompt:GetAttribute("StudsWide") or 5.5
	local bb = new("BillboardGui", {
		Name = prompt.Name, AlwaysOnTop = false, LightInfluence = 0,
		Size = UDim2.fromScale(studsWide, studsWide * H / W),
		Adornee = prompt.Parent, ResetOnSpawn = false, Active = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, holder)
	-- the design is laid out at W x H pixels; "fit" scales it to whatever size the billboard is on screen
	local fitFrame = new("Frame", { Name = "Fit", Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1 }, bb)
	local fit = new("UIScale", {}, fitFrame)
	local function refit() fit.Scale = math.max(bb.AbsoluteSize.X / W, 0.01) end
	bb:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
	refit()
	local root = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1 }, fitFrame)
	local scale = new("UIScale", { Scale = 0.6 }, root)

	-- wood stud panel
	local panel = new("ImageButton", {
		Name = "Panel", AutoButtonColor = false, Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4),
		Image = STUDS, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(36, 36), ImageTransparency = 0.9,
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true,
	}, root)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(105, 60, 32), Color3.fromRGB(40, 22, 12)) }, panel)
	new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, panel)

	-- orange stud key box
	local key = new("ImageLabel", {
		Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 10, 0.5, -2), AnchorPoint = Vector2.new(0, 0.5),
		Image = STUDS, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(30, 30), ImageTransparency = 0.7,
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2,
	}, panel)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(keyA, keyB) }, key)
	new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, key)
	local keyScale = new("UIScale", {}, key)
	local kt = new("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = keyText(prompt, inputType), FontFace = HEAVY,
		TextScaled = true, TextColor3 = Color3.new(1, 1, 1), ZIndex = 3,
	}, key)
	outline(kt, 2.5)
	new("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }, kt)

	local action = new("TextLabel", {
		Name = "Action", Size = UDim2.new(1, -76, 0, 28), Position = UDim2.fromOffset(66, 8), BackgroundTransparency = 1,
		Text = prompt.ActionText:upper(), FontFace = HEAVY, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.new(1, 1, 1), ZIndex = 2,
	}, panel)
	outline(action, 3)
	local object = new("TextLabel", {
		Name = "Object", Size = UDim2.new(1, -76, 0, 18), Position = UDim2.fromOffset(66, 37), BackgroundTransparency = 1,
		Text = prompt.ObjectText, FontFace = BOLD, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Color3.fromRGB(255, 214, 160), ZIndex = 2,
	}, panel)
	outline(object, 2)

	-- hold bar along the bottom
	local bar = new("Frame", { Size = UDim2.new(0, 0, 0, 5), Position = UDim2.new(0, 0, 1, -5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 3 }, panel)
	new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(120, 255, 120), Color3.fromRGB(20, 170, 60)) }, bar)

	-- shine sweep
	local shineLayer = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 4 }, panel)
	local shine = new("UIGradient", {
		Rotation = 20, Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.75),
			NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, shineLayer)
	local function sweep()
		shine.Offset = Vector2.new(-1, 0)
		tween(shine, 0.6, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Sine)
	end

	tween(root, 0.15, { GroupTransparency = 0 })
	tween(scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	sweep()

	-- tap / click the panel to hold
	panel.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			prompt:InputHoldBegin()
		end
	end)
	panel.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			prompt:InputHoldEnd()
		end
	end)

	local conns, holdTween = {}, nil
	table.insert(conns, prompt.PromptButtonHoldBegan:Connect(function()
		if holdTween then holdTween:Cancel() end
		holdTween = tween(bar, prompt.HoldDuration, { Size = UDim2.new(1, 0, 0, 5) }, Enum.EasingStyle.Linear)
		tween(keyScale, 0.1, { Scale = 0.9 })
	end))
	table.insert(conns, prompt.PromptButtonHoldEnded:Connect(function()
		if holdTween then holdTween:Cancel() end
		tween(bar, 0.2, { Size = UDim2.new(0, 0, 0, 5) })
		tween(keyScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Elastic)
	end))
	table.insert(conns, prompt.Triggered:Connect(function()
		keyScale.Scale = 1.15
		tween(keyScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		sweep()
	end))

	return function()
		for _, c in conns do c:Disconnect() end
		tween(scale, 0.15, { Scale = 0.7 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(root, 0.15, { GroupTransparency = 1 }).Completed:Wait()
		bb:Destroy()
	end
end

PPS.PromptShown:Connect(function(prompt, inputType)
	if not prompt:GetAttribute("OpensDonate") or prompt.Style == Enum.ProximityPromptStyle.Default or not prompt:GetAttribute("UIversePrompt") then return end -- only UIverse prompts
	local cleanup = build(prompt, inputType)
	prompt.PromptHidden:Wait()
	cleanup()
end)
]==]
assert(loadstring(promptSrc))
assert(game.GameId==10780187625 and not game:GetService("RunService"):IsRunning())
local cfg=assert(loadstring(configSrc))()
local SSS,SS,RS,SG=game.ServerScriptService,game.ServerStorage,game.ReplicatedStorage,game.StarterGui
local staged={}
local function stage(parent,v)
 assert(not parent:FindFirstChild(v.Name),v.Name)
 table.insert(staged,{parent,v})
 return v
end
local function scriptOf(parent,name,kind,src)
 local s=Instance.new(kind) s.Name=name s.Source=src
 return stage(parent,s)
end
local root=kit.Kit
local ui=root.Kit_StarterGui
local folder=stage(RS,root.Kit_ReplicatedStorage.UIverseDonate:Clone())
folder.DonateRemote:Destroy()
local config=Instance.new("ModuleScript") config.Name="Config" config.Source=configSrc config.Parent=folder
local list=Instance.new("StringValue") list.Name="TopDonators" list.Value="[]" stage(RS,list)
stage(SS,root.Kit_ServerStorage.DonationFXAssets:Clone())
local screen=board.Screen
local scale=screen.Size.Y/kit.Screen.Size.Y
local ground=assert(workspace:Raycast(screen.Position+screen.CFrame.RightVector*3,-Vector3.yAxis*30))
assert(math.abs(ground.Position.Y-779)<2)
for _,name in {"DonatePoint","DonateFXPoint"} do
 local p=stage(board,kit[name]:Clone())
 p.CanCollide=false p.Anchored=true p.CanTouch=false p.CanQuery=false p.Transparency=1
 local rel=kit.Screen.CFrame:ToObjectSpace(p.CFrame)
 p.CFrame=screen.CFrame*CFrame.new(rel.Position*scale)*rel.Rotation
 if name=="DonatePoint" then
  p.DonatePrompt.Enabled=true p.DonatePrompt.RequiresLineOfSight=false
 else
  for _,e in p:GetChildren() do if e:IsA("ParticleEmitter") then e.Enabled=false end end
 end
end
for _,face in {Enum.NormalId.Right,Enum.NormalId.Left} do
 local panel=ui.DonationBoard:Clone()
 if face==Enum.NormalId.Left then panel.Name="DonationBoardBack" end
 panel.Adornee=screen panel.Face=face panel.PixelsPerStud=ui.DonationBoard.PixelsPerStud/scale
 panel.MaxDistance=125 panel.Enabled=true panel.ResetOnSpawn=false
 panel.DonationBoardClient.Source=boardSrc
 stage(SG,panel)
end
local menu=stage(SG,ui.DonateSystem:Clone())
menu.DonateClient.Source=clientSrc
menu.Window.Header.Title.Dev.Text="PET HUNTERS"
menu.Window.Message.Text="Support Pet Hunters! Your donations count toward\nthe Top Donators leaderboard."
menu.Window.Footer.Text="Top 50 donors • Ranked by total Robux contributed"
local rows=menu.Window.Tiers
local first=rows.Row1:Clone()
first.Name="TinyTip" first.Parent=rows
for i,tier in cfg.Tiers do
 local row=if i==1 then first else rows["Row"..(i-1)]
 row.LayoutOrder=i
 local button=row.Tier
 button:SetAttribute("Index",i)
 button.Amount.Value.Text="..."
 button.RankBadge.Text.Text=tier.Rank
 button.TierName.Text=tier.Name
end
local v=stage(SG,ui.UIverseDonationClient:Clone())
v.DonationFX.Source=fxSrc v.UIversePrompts.Source=promptSrc
scriptOf(SSS,"DonationReceipts","ModuleScript",receiptSrc)
scriptOf(SSS,"DonationWorldFX","Script",worldSrc)
scriptOf(SSS,"DonationBoardServer","Script",serverSrc)
assert(screen.DonorsLeft and screen.DonorsRight)
local demo=workspace["UIverse UI Pack"].ServerScriptService.UIPackServer
assert(not RS:FindFirstChild("UIPack") and demo.Source:find("MarketplaceService.ProcessReceipt",1,true))
for _,p in SSS:GetDescendants() do
 if p:IsA("LuaSourceContainer") then assert(not p.Source:find("ProcessReceipt",1,true),p.Name) end
end
assert(#cfg.Tiers==9 and folder.DonationFX:IsA("RemoteEvent"))
if not apply then return #staged end
local backup=Instance.new("Folder")
backup.Name="BeforeDonations_"..os.time()
backup.Parent=SS
backup:SetAttribute("DemoEnabled",demo.Enabled)
backup:SetAttribute("BoardStream",board.ModelStreamingMode.Name)
demo.Enabled=false
screen.DonorsLeft.Parent=backup screen.DonorsRight.Parent=backup
screen:SetAttribute("PlazaY",ground.Position.Y)
board.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
for _,item in staged do item[2].Parent=item[1] end
game:GetService("ChangeHistoryService"):SetWaypoint("Pet Hunters UIverse donation products")
return backup.Name
