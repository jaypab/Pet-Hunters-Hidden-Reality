local src=game.ServerScriptService.DonationBoardServer.Source
local fn=assert(loadstring([[
local studio=true
local Http=game:GetService("HttpService")
local config=assert(loadstring(game.ReplicatedStorage.UIverseDonate.Config.Source))()
local newHandler=assert(loadstring(game.ServerScriptService.DonationReceipts.Source))()
local p={UserId=999,Name="Tester"}
local Players={GetPlayerByUserId=function() return p end,PlayerRemoving={Connect=function() end}}
local MPS,folder={},{}
local events={}
local SS={WaitForChild=function() return {Fire=function(_,id,name,n,fx) table.insert(events,{n,fx}) end} end}
local Instance={new=function() return {OnServerEvent={Connect=function(_,f) folder.trigger=f end}} end}
local os={clock=function() return #events*3+3 end}
]]..src:sub(src:find("local cache=",1,true),src:find("local function draw()",1,true)-1)..[[
local total=0
folder.trigger(p,20)
for i,t in config.Tiers do
 folder.trigger(p,i)
 task.wait()
 assert(#events==i and events[i][1]==t.Robux and events[i][2]==t.Effect)
 total+=t.Robux
end
local info={PlayerId=999,ProductId=config.Tiers[9].ProductId,CurrencySpent=0,PurchaseId="mock-id"}
MPS.ProcessReceipt(info)
MPS.ProcessReceipt(info)
task.wait()
assert(#events==10 and events[10][2]==10000 and index.values["999"]==total+10000)
return "9 Studio previews, invalid choice, zero-spend Studio receipt and duplicate passed"
]]))
return fn()
