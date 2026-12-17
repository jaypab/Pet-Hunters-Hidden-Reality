local config=assert(loadstring(game.ReplicatedStorage.UIverseDonate.Config.Source))()
local menu=game.StarterGui.DonateSystem:Clone()
local client=menu.DonateClient.Source
local function section(src,start,stop)
 return src:sub(assert(src:find(start,1,true)),assert(src:find(stop,1,true))-1)
end
local src=section(client,"local function commas","-- keep the window")..section(client,"local tiers =","local function sweep")..section(client,"local prompting=false","MPS.PromptProductPurchaseFinished")
local mock={GetProductInfoAsync=function(_,id) return {IsForSale=true,PriceInRobux=id%100} end,PromptProductPurchase=function(self,p,id) self.last=id end}
local test=assert(loadstring("local Config,win,MPS=... local isOpen=true local player={} local previewMode=false local folder={FindFirstChild=function() return MPS end} local function close() end function MPS:FireServer(i) self.preview=i end\n"..src..[[
for i,b in tiers do
 fetchPrice(i,b)
 buy(i)
 assert(MPS.last==Config.Tiers[i].ProductId and b.Amount.Value.Text==tostring(MPS.last%100))
 prompting=false
 previewMode=true
 fetchPrice(i,b)
 MPS.last=nil
 buy(i)
 assert(MPS.preview==i and MPS.last==nil and prices[i]==Config.Tiers[i].Robux)
 previewMode=false
end
return #tiers
]]))
assert(test(config,menu.Window,mock)==9)
menu:Destroy()
local world=game.ServerScriptService.DonationWorldFX.Source
local s=world:sub((assert(world:find("local bigQueue",1,true))))
local run=assert(loadstring([[
local task={spawn=function(fn,...) fn(...) end,wait=function() end}
local route={}
local broadcast={FireAllClients=function(_,id,name,a,t) table.insert(route,{"client",a,t}) end}
local EVENT={Event={Connect=function(self,fn) self.fn=fn end}}
local function parachute(id,n,a,t) table.insert(route,{"crate",a,t}) end
local function starfall(id,n,a) table.insert(route,{"starfall",a}) end
local function nuke(id,n,a) table.insert(route,{"nuke",a}) end
local function blimp(id,n,a) table.insert(route,{"blimp",a}) end
]]..s.."\nreturn EVENT.Event.fn,route"))
local fire,log=run()
for i,t in config.Tiers do fire(1,"Test",i,t.Effect) end
local j=1
for i,t in config.Tiers do
 assert(log[j][1]=="crate" and log[j+1][1]=="client" and log[j+1][3]==t.Effect)
 j+=2
 if i>=7 then assert(log[j][1]==({"blimp","nuke","starfall"})[i-6]) j+=1 end
end
assert(j==#log+1)
local fx=game.StarterGui.UIverseDonationClient.DonationFX.Source
local get=assert(loadstring("local rgb=Color3.fromRGB\n"..section(fx,"local TIERS =","local function new").."\nreturn tierFor"))()
assert(get(1)==get(5))
return "Nine previews, nine mock purchase prompts, tier effects, shared Tiny/Small and original event routing passed"
