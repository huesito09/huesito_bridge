lib.callback.register('huesito_bridge:server:playerData',function(src) return HB.GetPlayerData(src) end)
exports('Notify',function(src,data)
    if not HB.Source(src) or (type(data)~='table' and type(data)~='string') then return false,'invalid_arguments' end
    TriggerClientEvent('huesito_bridge:client:notify',src,data)
    return true -- dispatched, not delivery confirmation
end)
RegisterCommand('huesitobridge',function(src)
    if src~=0 and not HB.IsAdmin(src) then return end
    local lines = {}
    for k,v in pairs(HB.Providers()) do lines[#lines+1]=k..': '..v end
    table.sort(lines)
    local heading = Config.Locale=='es' and 'Proveedores activos' or 'Active providers'
    local msg = ('[huesito_bridge] v%s | %s\n%s'):format(HB.Version,heading,table.concat(lines,'\n'))
    if src==0 then print(msg) else TriggerClientEvent('huesito_bridge:client:diagnostics',src,msg) end
end,false)
AddEventHandler('onResourceStart',function(name)
    if name==GetCurrentResourceName() then print(('[huesito_bridge] v%s ready | framework: %s'):format(HB.Version,HB.Provider('Framework') or 'unavailable')) end
end)
