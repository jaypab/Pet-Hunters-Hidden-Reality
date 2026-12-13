local scripts={} for _,root in {game.ServerScriptService,game.ServerStorage.PetHunters,game.ReplicatedStorage.PetHunters,game.StarterPlayer.StarterPlayerScripts} do for _,s in root:GetDescendants() do if s:IsA("LuaSourceContainer") then scripts[s.Name]=s end end end 
local src=scripts.BiomeTravelWipe.Source
assert(loadstring(scripts.WorldService.Source))
assert(loadstring(scripts.ProgressionController.Source))
local gui=Instance.new("Folder")
gui.Name="PlayerGui"
local function signal()
 local t={}
 function t:Connect(fn) self.fn=fn return self end
 return t
end
local p={CharacterRemoving=signal(),Character={FindFirstChild=function() return {Position=Vector3.zero} end}}
function p:WaitForChild() return gui end
function p:GetAttribute() return self.world end
local controller={Owner={Settings={ReducedEffects=false}},Connections={}}
local remote={OnClientEvent=signal()}
local edits=src
edits=edits:gsub("Run.RenderStepped:Wait%(%)","task.wait()")
local fx=assert(loadstring("local Players=...\n"..edits))({LocalPlayer=p})
for _,v in {Vector2.new(1920,1080),Vector2.new(3840,2160),Vector2.new(1280,720),Vector2.new(900,1440),Vector2.new(5120,1440)} do
 local cell,x,y=fx.layout(v)
 assert(cell*x>=v.X and cell*y>=v.Y and x*y<=320 and (x+y)*.012+.16<1.5)
end
local reset=fx.bind(controller,remote)
local count=0
function remote:FireServer(seq)
 count+=1
 if seq==3 then assert(#gui:GetChildren()==0) return end
 local layer=gui.BiomeTravelWipe.Wipe
 assert(layer.BackgroundTransparency==0 and #layer:GetChildren()>0)
 self.OnClientEvent.fn(if seq==2 then "Cancel" else "Commit",seq)
end
for i=1,4 do
 p.world=if i==1 then 1 else 0
 controller.Owner.Settings.ReducedEffects=i==3
 remote.OnClientEvent.fn("Cover",i,p.world,Vector3.zero)
 assert(#gui:GetChildren()==0 and count==i)
end
reset() gui:Destroy()
return "Wipe cover, commit, cancel, reduced effects and five viewport sizes passed"
