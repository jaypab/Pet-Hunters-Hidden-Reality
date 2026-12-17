local gui=game.StarterGui
local board=workspace:FindFirstChild("TopDonorsDisplay",true)
local fx=board.DonateFXPoint
assert(#fx:GetChildren()==15 and board.DonatePoint.DonatePrompt.Enabled)
assert(board.ModelStreamingMode==Enum.ModelStreamingMode.Persistent)
local cfg=assert(loadstring(game.ReplicatedStorage.UIverseDonate.Config.Source))()
local menu=gui.DonateSystem
local rows=menu.Window.Tiers
local count=0
for _,row in rows:GetChildren() do
 if row:IsA("Frame") then
  local i=row.LayoutOrder
  local button=row.Tier
  assert(button:GetAttribute("Index")==i and cfg.Tiers[i].Name==button.TierName.Text and button.RankBadge.Text.Text==cfg.Tiers[i].Rank)
  count+=1
 end
end
assert(count==9)
for _,name in {"DonationBoard","DonationBoardBack"} do
 local panel=gui[name]:Clone()
 assert(panel.Enabled and panel.Adornee==board.Screen)
 assert(panel.Face==(if name=="DonationBoard" then Enum.NormalId.Right else Enum.NormalId.Left))
 local code=panel.DonationBoardClient.Source
 code=code:sub(1,assert(code:find("data.Changed:Connect",1,true))-1)
 local mock=Instance.new("StringValue")
 mock.Value='[{"name":"Tiny","userId":1,"value":1},{"name":"Two","userId":2,"value":2},{"name":"Three","userId":3,"value":3},{"name":"Four","userId":4,"value":4}]'
 code=code:gsub("local data = game.ReplicatedStorage:WaitForChild%(%\"TopDonators%\"%)","local data=mock")
 assert(loadstring("local script,mock=...\n"..code.."\ndraw()"))(panel.DonationBoardClient,mock)
 assert(panel.Podium.Rank1.Face.Pill.Amount.Text=="1" and panel.Rows.Rank4.PlayerName.Text=="Four")
 panel:Destroy() mock:Destroy()
end
local assets=game.ServerStorage.DonationFXAssets
for _,name in {"Blimp","RobuxNuke","Portal","Meteor","ImpactVisuals","FloorAmbiance"} do assert(assets:FindFirstChild(name)) end
assert(assets.RobuxNuke.ThrustEmitPoint.SmokeRing)
for _,root in {gui.DonateSystem,gui.UIverseDonationClient,gui.DonationBoard,gui.DonationBoardBack,game.ServerScriptService} do
 for _,s in root:GetDescendants() do if s:IsA("BaseScript") and (s.Name:find("Donat") or s.Name=="UIversePrompts") then assert(s.Enabled and loadstring(s.Source)) end end
end
return "Nine buttons, two board renders, 15 emitters, six FX assets and installed scripts passed"
