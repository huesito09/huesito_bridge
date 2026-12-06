local function player(src, framework)
    if not HB.Source(src) then return nil, 'invalid_player' end
    if framework == 'esx' then return exports.es_extended:getSharedObject().GetPlayerFromId(src) end
    if framework == 'qbcore' then return exports['qb-core']:GetCoreObject().Functions.GetPlayer(src) end
    if framework == 'qbox' then return exports.qbx_core:GetPlayer(src) end
    return nil, 'unsupported_framework'
end
HB.Player = function(src, framework) return HB.Call('Framework','GetPlayer',player,src,framework) end
local function getData(src)
    local f,e = HB.Provider('Framework'); if not f then return nil,e end
    if not HB.Source(src) then return nil,'invalid_player' end
    if f == 'custom' then return HB.RunCustom('Framework','GetPlayerData',src) end
    if f == 'standalone' then return { source=src, identifier=GetPlayerIdentifierByType(src,'license'), name=GetPlayerName(src) } end
    local p = player(src,f); if not p then return nil,'player_not_loaded' end
    if f == 'esx' then return {source=src, identifier=p.getIdentifier(), name=p.getName(), job=HB.Job(p.getJob())} end
    local d = p.PlayerData; local c = d.charinfo or {}
    return {source=src, identifier=d.citizenid, name=((c.firstname or '') .. ' ' .. (c.lastname or '')):match('^%s*(.-)%s*$'), job=HB.Job(d.job), gang=HB.Job(d.gang)}
end
HB.GetPlayerData = function(src) return HB.Call('Framework','GetPlayerData',getData,src) end
exports('GetPlayerData',HB.GetPlayerData)
for _, field in ipairs({'identifier','name','job','gang'}) do
    local name = ({identifier='GetIdentifier',name='GetName',job='GetJob',gang='GetGang'})[field]
    exports(name,function(src) local d,e=HB.GetPlayerData(src); if not d then return nil,e end; return d[field] end)
end
exports('HasJob',function(src,name,grade,duty)
    local d=HB.GetPlayerData(src); local j=d and d.job
    return j ~= nil and j.name == name and j.grade >= (tonumber(grade) or 0) and (not duty or j.onDuty)
end)
-- Optional resource-specific policy; existing callers retain the global defaults.
function HB.IsAdmin(src, policy)
    if not HB.Source(src) then return false end
    policy = policy or Config.Admin
    if type(policy) ~= 'table' then return false end
    if type(policy.Ace)=='string' and policy.Ace~='' and IsPlayerAceAllowed(src,policy.Ace) then return true end
    local f=HB.Provider('Framework')
    local v=HB.Call('Framework','IsAdmin',function()
        if f=='custom' then return HB.RunCustom('Framework','IsAdmin',src,policy) end
        if f=='esx' then local p=player(src,f); return p and (policy.ESXGroups or {})[p.getGroup()] == true end
        if f=='qbcore' then
            local core=exports['qb-core']:GetCoreObject()
            for _, permission in ipairs(policy.QBPermissions or {}) do if core.Functions.HasPermission(src,permission) then return true end end
        end
        -- Qbox uses the resource-specific ACE permission.
        return false
    end)
    return v == true
end
exports('IsAdmin',HB.IsAdmin)
local function getJobs()
    local f,e=HB.Provider('Framework'); if not f then return nil,e end
    local jobs
    if f=='esx' then
        local core=exports.es_extended:getSharedObject()
        jobs=(core.GetJobs and core.GetJobs()) or core.Jobs
    elseif f=='qbcore' then jobs=exports['qb-core']:GetCoreObject().Shared.Jobs
    elseif f=='qbox' then jobs=exports.qbx_core:GetJobs()
    elseif f=='custom' then jobs=HB.RunCustom('Framework','GetJobs')
    elseif f=='standalone' then return {} end
    if type(jobs)~='table' then return nil,'jobs_unavailable' end
    local result={}
    for name,j in pairs(jobs) do
        if type(name)=='string' and type(j)=='table' then
            local grades={}
            for k,g in pairs(j.grades or {}) do
                if type(g)=='table' then
                    local n=tonumber(g.grade or k)
                    if n and n>=0 and n%1==0 then grades[#grades+1]={grade=n,label=g.label or g.name or tostring(n)} end
                end
            end
            table.sort(grades,function(a,b) return a.grade<b.grade end)
            result[#result+1]={name=name,label=j.label or name,grades=grades}
        end
    end
    table.sort(result,function(a,b) return a.name<b.name end)
    return result
end
exports('GetJobs',function() return HB.Call('Framework','GetJobs',getJobs) end)
local function money(method,src,account,amount,reason)
    if not HB.Source(src) then return nil,'invalid_player' end
    if not HB.String(account) then return nil,'invalid_account' end
    if method~='GetMoney' and not HB.Amount(amount) then return nil,'invalid_amount' end
    local f,e=HB.Provider('Framework'); if not f then return nil,e end
    if f=='custom' then return HB.RunCustom('Framework',method,src,account,amount,reason) end
    local mapped=Config.MoneyAccounts[f] and Config.MoneyAccounts[f][account]; if not mapped then return nil,'unsupported_account' end
    local p=player(src,f); if not p then return nil,'player_not_loaded' end
    reason=type(reason)=='string' and reason or 'huesito_bridge'
    if f=='esx' then
        local a=p.getAccount(mapped); if not a then return nil,'account_not_found' end
        if method=='GetMoney' then return a.money end
        if method=='RemoveMoney' then
            if a.money<amount then return false,'insufficient_funds' end
            if p.tryRemoveAccountMoney then return p.tryRemoveAccountMoney(mapped,amount,reason) end
            local r=p.removeAccountMoney(mapped,amount,reason); return r~=false
        end
        local r=p.addAccountMoney(mapped,amount,reason); return r~=false
    end
    local balance=p.PlayerData.money and p.PlayerData.money[mapped]
    if type(balance)~='number' then return nil,'account_not_found' end
    if method=='GetMoney' then return balance end
    if method=='RemoveMoney' and balance<amount then return false,'insufficient_funds' end
    if f=='qbox' then
        if method=='AddMoney' then return exports.qbx_core:AddMoney(src,mapped,amount,reason) end
        return exports.qbx_core:RemoveMoney(src,mapped,amount,reason)
    end
    return p.Functions[method](mapped,amount,reason)
end
exports('GetMoney',function(src,account) return HB.Call('Framework','GetMoney',money,'GetMoney',src,account) end)
for _, method in ipairs({'AddMoney','RemoveMoney'}) do
    exports(method,function(...) return HB.Result(HB.Call('Framework',method,money,method,...)) end)
end
