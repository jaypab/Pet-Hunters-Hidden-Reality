local apply=false
assert(game.PlaceId==135254592668471 and not game:GetService("RunService"):IsRunning())
local service=game.ServerScriptService.PetHunters.Services.WorldService
local old=service.Source
assert(old:find("task.spawn(transfer,player,destination,0,gate.Position,20)",1,true))
local src,n=old:gsub("if worldId>0 and valid%(%) then","-- Both portal directions use the same cover and commit sequence. The plaza is world 0.\n    if valid() then")
assert(n==1 and loadstring(src))
if not apply then return "compiled" end
local backup=Instance.new("Folder")
backup.Name="BeforeReturnWipe_"..os.time()
backup.Parent=game.ServerStorage
service:Clone().Parent=backup
game:GetService("ScriptEditorService"):UpdateSourceAsync(service,function(current)
 assert(current==old)
 return src
end)
assert(service.Source==src)
game:GetService("ChangeHistoryService"):SetWaypoint("Return portal checkerboard wipe")
return backup.Name
