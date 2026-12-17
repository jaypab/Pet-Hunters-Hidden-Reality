local root=Instance.new("Folder")
local board=workspace:FindFirstChild("TopDonorsDisplay",true):Clone()
board.Parent=root
local camera=Instance.new("Camera")
camera.Name="CurrentCamera"
camera.Parent=root
for _,obj in game.ServerStorage.DonationFXAssets:GetChildren() do obj:Clone().Parent=root end
local src=game.StarterGui.UIverseDonationClient.DonationFX.Source
root.Blimp:SetAttribute("ShowCenter",Vector3.zero)
root.Blimp:SetAttribute("ShowStart",96)
root.Blimp:SetAttribute("OrbitSpeed",0.17)
src=src:gsub("workspace:GetServerTimeNow%(%)","100")
local test=assert(loadstring([[
local workspace=...
local TS=game:GetService("TweenService")
local player=Instance.new("Folder")
player.Parent=workspace
local pg=Instance.new("Folder")
pg.Name="PlayerGui"
pg.Parent=player
local task={delay=function() end,wait=function() end,spawn=function(f,...) f(...) end}
local function warn(...) error(table.concat({...}," ")) end
local FX={OnClientEvent={Connect=function(self,fn) self.fire=fn end}}
local RunService={IsStudio=function() return false end,RenderStepped={Connect=function() return {} end},BindToRenderStep=function(self,name,priority,fn) self[name]=fn end}
]]..src:sub((src:find("local ROBUX",1,true))).."\n"..[[
local cfg=assert(loadstring(game.ReplicatedStorage.UIverseDonate.Config.Source))()
for i,t in cfg.Tiers do
 cinematic=false
 RunService.DonationEventCam=nil
 FX.OnClientEvent.fire(1,"Tester",t.Robux,t.Effect)
 if i>=7 then
  assert(RunService.DonationEventCam)
  RunService.DonationEventCam(.016)
  assert(workspace.CurrentCamera.CameraType==Enum.CameraType.Scriptable)
 end
end
assert(#gui:GetChildren()>=6)
return "9 client FX paths passed"
]]))
local ok,res=pcall(test,root)
root:Destroy()
assert(ok,res)
return res
