local config=assert(loadstring(game.ReplicatedStorage.UIverseDonate.Config.Source))()
local newHandler=assert(loadstring(game.ServerScriptService.DonationReceipts.Source))()
local events={}
local function memory()
 local m={values={}}
 function m:UpdateAsync(k,f)
  if self.fail then error("simulated write failure") end
  self.values[k]=f(self.values[k])
  return self.values[k]
 end
 return m
end
local a,b=memory(),memory()
local handle=newHandler(config.Tiers,a,b,function(uid,amount,effect)
 table.insert(events,{uid,amount,effect})
end)
local expected={3745598889,3745599032,3745599209,3745599371,3745599478,3745599603,3745599978,3745600180,3745600312}
local prices={1,5,10,15,50,100,500,1000,10000}
local paid={1,2,4,6,20,40,200,400,4000}
local grant=Enum.ProductPurchaseDecision.PurchaseGranted
local retry=Enum.ProductPurchaseDecision.NotProcessedYet
local total=0
for i,id in expected do
 local tier=config.Tiers[i]
 assert(tier.ProductId==id and tier.Robux==prices[i] and tier.Effect==math.max(5,prices[i]))
 local info={PlayerId=987,ProductId=id,PurchaseId="sample"..i,CurrencySpent=paid[i]}
 assert(handle(info)==grant and handle(info)==grant)
 total+=paid[i]
 task.wait()
 assert(#events==i and events[i][2]==paid[i] and events[i][3]==tier.Effect)
 assert(a.values["987"].total==total and b.values["987"]==total)
end
assert(handle({PlayerId=987,ProductId=123,PurchaseId="fake",CurrencySpent=10})==retry)
local nextOne={PlayerId=987,ProductId=expected[1],PurchaseId="new",CurrencySpent=1}
a.fail=true assert(handle(nextOne)==retry) a.fail=false
b.fail=true assert(handle(nextOne)==retry) b.fail=false
assert(handle(nextOne)==grant)
task.wait()
assert(#events==10 and a.values["987"].total==total+1 and b.values["987"]==total+1)
return "9 products, regional amounts, duplicate, unknown and write retries passed. Total "..b.values["987"]
