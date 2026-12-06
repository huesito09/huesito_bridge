local registered,resources,adapters={},{ox_lib=true},{}
exports=setmetatable({},{__call=function(_,n,f) registered[n]=f end,__index=function(_,n) return assert(adapters[n],n) end})
function GetResourceState(n) return resources[n] and 'started' or 'missing' end
function RegisterNetEvent() end
function AddEventHandler() end
function GetCurrentResourceName() return 'huesito_bridge' end
local caller='garage'
function GetInvokingResource() return caller end
function DoesEntityExist(n) return n==10 end
function GetEntityType() return 2 end
function NetworkGetEntityIsNetworked() return true end
local control=true; function NetworkHasControlOfEntity() return control end
local fuel=50; function GetVehicleFuelLevel() return fuel end
function SetVehicleFuelLevel(_,n) fuel=n end
local notified
lib={notify=function(d) notified=d end,showTextUI=function() end,hideTextUI=function() end,progressActive=function() return false end,progressBar=function() return true end,callback={await=function() return {identifier='QBX'} end}}
dofile('config.lua'); dofile('shared/core.lua'); dofile('client/custom.lua'); dofile('client/framework.lua'); dofile('client/ui.lua'); dofile('client/fuel.lua'); dofile('client/target.lua')
local n=0; local function check(v,m) assert(v,m); n=n+1 end
check(registered.Notify({description='Test',type='info'}) and notified.type=='inform','ox notify')
Config.Notification='esx_notify'; check(not registered.Notify('test'),'strict provider')
resources.esx_notify=true; adapters.esx_notify={Notify=function(_,kind,time,msg) notified={type=kind,description=msg} end}
check(registered.Notify('test') and notified.type=='info','ESX notify')
check(registered.GetFuel(10)==50,'fuel read')
check(registered.SetFuel(10,120) and fuel==100,'clamp')
control=false; check(not registered.SetFuel(10,20),'control')
check(registered.GetFuel(11)==nil,'invalid vehicle')
check(registered.ShowTextUI('Garage'),'text UI')
caller='other'; check(not registered.HideTextUI(),'owner protection'); caller='garage'; check(registered.HideTextUI(),'owner hide')
check(registered.ProgressBar({duration=1000,label='test'}),'progress')
resources.ox_target=true; local removed
adapters.ox_target={addBoxZone=function(_,d) assert(d.options[1].onSelect); return 42 end,removeZone=function(_,id) removed=id end}
local zone=registered.AddBoxZone({coords={x=0,y=0,z=0},size={x=2,y=2,z=2},options={{label='garage',onSelect=function() end}}})
check(type(zone)=='string','zone add'); caller='other'; check(not registered.RemoveZone(zone),'zone ownership'); caller='garage'; check(registered.RemoveZone(zone) and removed==42,'zone remove')
resources.qbx_core=true; check(registered.GetIdentifier()=='QBX','Qbox client native callback')
print(('PASS: %d client mock assertions'):format(n))
