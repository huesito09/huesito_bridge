-- Run from resource root: lua5.4 tests/server_mock.lua (no FiveM required).
local registered, resources, adapters = {}, {}, {}
exports = setmetatable({}, {__call=function(_,n,f) registered[n]=f end,__index=function(_,n) return assert(adapters[n],n) end})
function GetResourceState(n) return resources[n] and 'started' or 'missing' end
function GetPlayerName(n) return n==1 and 'Test' or nil end
function GetPlayerIdentifierByType() return 'license:test' end
function IsPlayerAceAllowed() return false end
function RegisterCommand() end
function AddEventHandler() end
function GetCurrentResourceName() return 'huesito_bridge' end
function TriggerClientEvent() end
lib={callback={register=function() end}}
dofile('config.lua'); dofile('shared/core.lua'); dofile('server/custom.lua'); dofile('server/framework.lua'); dofile('server/inventory.lua'); dofile('server/vehiclekeys.lua'); dofile('server/main.lua')
local n=0
local function check(ok,msg) assert(ok,msg); n=n+1 end
resources.es_extended=true; resources.ox_lib=true
local balance,items=1000,3
local xp={getIdentifier=function() return 'char1:test' end,getName=function() return 'Test Character' end,getJob=function() return {name='mechanic',grade=2} end,getGroup=function() return 'admin' end,getAccount=function(account) if account=='bank' then return {money=balance} end end,removeAccountMoney=function(_,a) balance=balance-a end,addAccountMoney=function(_,a) balance=balance+a end,getInventoryItem=function(item) if item=='water' then return {count=items} end end,canCarryItem=function(_,c) return c+items<=10 end,addInventoryItem=function(_,c) items=items+c end,removeInventoryItem=function(_,c) items=items-c end}
adapters.es_extended={getSharedObject=function() return {GetPlayerFromId=function() return xp end} end}
check(registered.GetProvider('Framework')=='esx','ESX detection')
check(registered.GetIdentifier(1)=='char1:test','identifier')
check(registered.HasJob(1,'mechanic',2,true),'job')
check(not registered.HasJob(1,'mechanic',3),'grade')
check(registered.IsAdmin(1),'admin')
check(not registered.IsAdmin(99),'invalid admin')
check(registered.GetMoney(1,'bank')==1000,'balance')
check(registered.RemoveMoney(1,'bank',500) and balance==500,'ESX remove')
check(not registered.RemoveMoney(1,'bank',501) and balance==500,'insufficient')
check(not registered.RemoveMoney(1,'bank',-1),'negative')
check(not registered.AddMoney(1,'bank',0/0),'NaN')
check(not registered.AddMoney(1,'bank',1.1),'fraction')
check(not registered.AddMoney(99,'bank',10),'invalid player')
check(registered.AddMoney(1,'bank',50) and balance==550,'ESX add')
check(registered.GetItemCount(1,'water')==3,'count')
check(registered.AddItem(1,'water',2) and items==5,'add items')
check(not registered.AddItem(1,'water',10) and items==5,'capacity')
check(registered.RemoveItem(1,'water',2) and items==3,'remove items')
check(not registered.RemoveItem(1,'water',4),'insufficient items')
check(not registered.RemoveItem(1,'water',1,{foo=true}),'metadata reject')
resources.ox_inventory=true
adapters.ox_inventory={GetItemCount=function(_,src,item,meta,strict) return strict and 2 or 5 end,AddItem=function() return false,'inventory_full' end,RemoveItem=function() return true end}
check(registered.GetProvider('Inventory')=='ox_inventory','ox priority')
check(registered.GetItemCount(1,'water',{x=1})==2,'ox strict metadata')
local ok,err=registered.AddItem(1,'water',1); check(not ok and err=='inventory_full','ox error')
resources['qb-core']=true
local qb={PlayerData={citizenid='QB1',job={name='police',grade={level=3},onduty=false},money={bank=100}},Functions={RemoveMoney=function(_,a) return a==10 end,AddMoney=function() return true end}}
adapters['qb-core']={GetCoreObject=function() return {Functions={GetPlayer=function() return qb end,HasPermission=function() return false end}} end}
check(registered.GetProvider('Framework')=='qbcore','QB priority')
check(registered.GetJob(1).grade==3,'QB grade')
check(not registered.HasJob(1,'police',1,true),'duty')
check(registered.RemoveMoney(1,'bank',10),'QB remove')
check(not registered.RemoveMoney(1,'black_money',10),'dirty money not mapped')
resources.qbx_core=true
adapters.qbx_core={GetPlayer=function() return qb end,RemoveMoney=function(_,src,account,amount) return src==1 and account=='bank' and amount==10 end}
check(registered.GetProvider('Framework')=='qbox','Qbox priority')
check(registered.RemoveMoney(1,'bank',10),'Qbox native remove')
Config.Framework='esx'; resources.es_extended=false
check(registered.GetProvider('Framework')==nil,'strict missing provider')
Config.Framework='custom'; HB.Custom.Framework={GetPlayerData=function() return {identifier='custom'} end}
check(registered.GetIdentifier(1)=='custom','custom')
Config.Framework='standalone'; check(registered.GetIdentifier(1)=='license:test','standalone')
check(not registered.GiveKeys(1,nil,'TEST'),'no keys provider')
print(('PASS: %d server mock assertions'):format(n))
