local function data()
    local f,e=HB.Provider('Framework'); if not f then return nil,e end
    if f=='custom' then return HB.RunCustom('Framework','GetPlayerData') end
    if f=='standalone' then return {name=GetPlayerName(PlayerId())} end
    local d
    if f=='esx' then
        d=exports.es_extended:getSharedObject().GetPlayerData()
        if not d or not d.job then return nil,'player_not_loaded' end
        return {identifier=d.identifier,name=d.name,job=HB.Job(d.job)}
    elseif f=='qbcore' then d=exports['qb-core']:GetCoreObject().Functions.GetPlayerData()
    elseif f=='qbox' then
        -- Native Qbox: request only this client's normalized character data.
        return lib.callback.await('huesito_bridge:server:playerData',250)
    end
    if not d or not d.citizenid then return nil,'player_not_loaded' end
    local c=d.charinfo or {}
    return {identifier=d.citizenid,name=((c.firstname or '')..' '..(c.lastname or '')):match('^%s*(.-)%s*$'),job=HB.Job(d.job),gang=HB.Job(d.gang)}
end
local function getData() return HB.Call('Framework','GetPlayerData',data) end
exports('GetPlayerData',getData)
for _,field in ipairs({'identifier','name','job','gang'}) do
    local name=({identifier='GetIdentifier',name='GetName',job='GetJob',gang='GetGang'})[field]
    exports(name,function() local d,e=getData(); if not d then return nil,e end; return d[field] end)
end
