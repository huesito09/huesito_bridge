-- Consumers must re-read server-side player data; no client-supplied job is trusted.
local function changed(src)
    if HB.Source(src) then TriggerEvent('huesito_bridge:server:playerChanged',src) end
end
AddEventHandler('esx:playerLoaded',function(src) if HB.Provider('Framework')=='esx' then changed(src) end end)
AddEventHandler('esx:setJob',function(src) if HB.Provider('Framework')=='esx' then changed(src) end end)
AddEventHandler('QBCore:Server:OnJobUpdate',function(src)
    local f=HB.Provider('Framework'); if f=='qbcore' or f=='qbox' then changed(src) end
end)
-- QBCore/Qbox character-ready is also synchronized by the client load event.
