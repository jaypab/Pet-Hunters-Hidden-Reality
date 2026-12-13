local scripts={} for _,root in {game.ServerScriptService,game.ServerStorage.PetHunters,game.ReplicatedStorage.PetHunters,game.StarterPlayer.StarterPlayerScripts} do for _,s in root:GetDescendants() do if s:IsA("LuaSourceContainer") then scripts[s.Name]=s end end end local worlds=table.clone(assert(loadstring(scripts.WorldConfig.Source))())
local count=#worlds
worlds[count+1]={Name="Test Island",InstanceName="Biome7",Price=0,Available=false}
local fragment=scripts.ProgressionService.Source:match("local worlds={}%s+for id,config in ipairs%(Worlds%).-\n    end")
assert(fragment)
local rows=assert(loadstring("local Worlds,World,profile=...\n"..fragment.."\nreturn worlds"))(worlds,{IsReady=function(_,i)return worlds[i].Available end},{UnlockedWorlds={['1']=true,['2']=true,['3']=true,['4']=true,['5']=true,['6']=true}})
local host=Instance.new("Folder")
local gui=Instance.new("Folder",host) gui.Name="PlayerGui"
local code=scripts.ProgressionView.Source:gsub('local Players = game:GetService%("Players"%)','local script,Players=...')
local view=assert(loadstring(code))(scripts.ProgressionView,{LocalPlayer=host})
local world=view.new(function()end,true,nil)
world:Apply({Open=true,Category="Worlds",Menu="Worlds",Message="",Worlds=rows})
assert(#world.Rows==count+1 and world.Rows[6].Data.Title=="Mushroom Swamp" and world.Rows[count+1].Data.Button=="Coming soon")
rows[count+1].Ready=true rows[count+1].Unlocked=true
world:RenderRows()
assert(world.Rows[count+1].Data.Action=="TravelWorld" and world.Rows[count+1].Data.Payload.Id==count+1)
world:Destroy() host:Destroy()
return "In-memory catalog test passed for additional entry, live count "..#assert(loadstring(scripts.WorldConfig.Source))()
