local function changed() TriggerEvent('huesito_bridge:client:playerChanged') end
local function unloaded() TriggerEvent('huesito_bridge:client:playerUnloaded') end
RegisterNetEvent('esx:playerLoaded',function() if HB.Provider('Framework')=='esx' then changed() end end)
RegisterNetEvent('esx:onPlayerLogout',function() if HB.Provider('Framework')=='esx' then unloaded() end end)
RegisterNetEvent('QBCore:Client:OnPlayerLoaded',function()
    local f=HB.Provider('Framework'); if f=='qbcore' or f=='qbox' then changed() end
end)
RegisterNetEvent('QBCore:Client:OnPlayerUnload',function()
    local f=HB.Provider('Framework'); if f=='qbcore' or f=='qbox' then unloaded() end
end)
RegisterNetEvent('qbx_core:client:playerLoggedOut',function() if HB.Provider('Framework')=='qbox' then unloaded() end end)
