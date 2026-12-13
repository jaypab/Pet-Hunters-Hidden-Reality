local scripts={} for _,root in {game.ServerScriptService,game.ServerStorage.PetHunters,game.ReplicatedStorage.PetHunters,game.StarterPlayer.StarterPlayerScripts} do for _,s in root:GetDescendants() do if s:IsA("LuaSourceContainer") then scripts[s.Name]=s end end end 
local src=scripts.WorldService.Source
local a=assert(src:find("local pending={}",1,true))
local b=assert(src:find("function Service:Travel",a,true))
local code=src:sub(a,b-1):gsub('local wipe=Instance.new%("RemoteEvent"%)','local wipe=fake')
local run=assert(loadstring([[
local fake,player,mode=...
local Players=player.Parent
local root={Position=Vector3.zero}
local function livingRoot(p) return root end
local Data={Get=function() return true end}
local Training={SetActive=function() end}
local Inventory={Close=function() end,Publish=function() end}
local workspace={StreamingEnabled=false}
local Config={TravelCooldown=3}
local lastTravel=if mode.id==0 then {[player]={Id=1,At=0}} else {}
local clock=0
local os={clock=function() return clock end}
local task={wait=function() clock+=.1 end}
]]..code..[[
local log={}
function fake:FireClient(p,phase,token,id,target)
 table.insert(log,phase)
 if phase=="Cover" then
  assert(p==player and id==mode.id and target==Vector3.new(0,0,1234))
  covered({},token)
  covered(player,token+1)
  assert(covers[player]==token)
  if mode.cancel then root.Position=Vector3.new(160,0,0) end
  if not mode.timeout then covered(player,token) end
 end
end
function player.Character:PivotTo(target) table.insert(log,"Pivot") end
function player:SetAttribute(key,id) assert(key=="CurrentWorldId" and id==mode.id) end
local function go() return transfer(player,CFrame.new(0,0,1234),mode.id,Vector3.zero,12) end
local ok=go()
assert(not pending[player] and not covers[player])
if ok then assert(not go()) end
return table.concat(log,","),clock
]]))
for _,mode in {{id=1},{id=2},{id=3},{id=4},{id=5},{id=6},{id=1,cancel=true},{id=2,timeout=true},{id=0},{id=0,timeout=true},{id=0,cancel=true}} do
 local log,clock=run({},{Character={},Parent={}},mode)
 assert(log==(if mode.cancel then "Cover,Cancel" else "Cover,Pivot,Commit"),log)
 assert(if mode.timeout then clock>=1.5 and clock<1.7 else clock==0)
end
return "Transfer checks passed"
