local root=Instance.new("Folder")
local board=workspace:FindFirstChild("TopDonorsDisplay",true):Clone()
board.Parent=root
local src=game.ServerScriptService.DonationWorldFX.Source
src=src:sub(src:find("local HEAVY",1,true),src:find("local bigQueue",1,true)-1):gsub("s:Play%(%)","")
src=src:gsub("workspace:GetServerTimeNow%(%)","100")
local fn=assert(loadstring([[
local workspace,ASSETS=...
local Lighting=Instance.new("Folder")
Lighting.Parent=workspace
local task={wait=function() end,delay=function() end,spawn=function() end}
local RunService={Heartbeat={Connect=function() return {} end}}
local Debris={AddItem=function() end}
local TS={Create=function(_,o,info,props)
 if o~=Lighting then for k,v in props do o[k]=v end end
 return {Play=function() end,Completed={Wait=function() end}}
end}
]]..src:gsub("Lighting.ClockTime","12"):gsub("Lighting.Brightness","1")..[[
parachute(1,"Test",1,5)
starfall(1,"Test",4000)
assert(workspace.Portal.Position.Y>1000 and workspace.Meteor.Position.Y>779)
assert(Lighting.StarfallFlash)
blimp(1,"Test",200)
assert(workspace.Blimp:GetAttribute("ShowStart")==100)
nuke(1,"Test",400)
return #workspace:GetDescendants()
]]))
local ok,res=pcall(fn,root,game.ServerStorage.DonationFXAssets)
root:Destroy()
assert(ok,res)
return res
