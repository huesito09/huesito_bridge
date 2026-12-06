HB = { Custom = {}, Version = '1.1.0' }
local providers = {
    Framework = {{'qbox','qbx_core'},{'qbcore','qb-core'},{'esx','es_extended'},{'standalone'}},
    Inventory = {{'ox_inventory','ox_inventory'},{'qb-inventory','qb-inventory'},{'esx','es_extended'},{'none'}},
    Notification = {{'ox_lib','ox_lib'},{'esx_notify','esx_notify'},{'qbcore','qb-core'},{'native'}},
    Target = {{'ox_target','ox_target'},{'qb-target','qb-target'},{'none'}},
    Fuel = {{'ox_fuel','ox_fuel'},{'LegacyFuel','LegacyFuel'},{'ps-fuel','ps-fuel'},{'qb-fuel','qb-fuel'},{'native'}},
    VehicleKeys = {{'qbx_vehiclekeys','qbx_vehiclekeys'},{'qb-vehiclekeys','qb-vehiclekeys'},{'none'}},
    TextUI = {{'ox_lib','ox_lib'},{'none'}}, ProgressBar = {{'ox_lib','ox_lib'},{'none'}}
}
function HB.Provider(category)
    local selected = Config[category] or 'auto'
    if selected == 'custom' then
        if HB.Custom[category] then return 'custom' end
        return nil, 'custom_unconfigured'
    end
    for _, p in ipairs(providers[category] or {}) do
        if (selected == 'auto' or selected == p[1]) then
            local compatible = not (category == 'Inventory' and p[1] == 'esx' and HB.Provider('Framework') ~= 'esx')
            if compatible and (not p[2] or GetResourceState(p[2]) == 'started') then return p[1] end
            if selected ~= 'auto' then return nil, 'provider_unavailable' end
        end
    end
    return nil, 'invalid_provider'
end
function HB.Call(category, method, fn, ...)
    local ok, a, b = pcall(fn, ...)
    if not ok then
        if Config.Debug then print(('[huesito_bridge] %s.%s: %s'):format(category, method, tostring(a))) end
        return nil, 'provider_error'
    end
    return a, b
end
function HB.RunCustom(category, method, ...)
    local fn = HB.Custom[category] and HB.Custom[category][method]
    if type(fn) ~= 'function' then return nil, 'unsupported_operation' end
    return HB.Call(category, method, fn, ...)
end
function HB.Finite(n) return type(n) == 'number' and n == n and math.abs(n) < math.huge end
function HB.Amount(n) return HB.Finite(n) and n > 0 and n <= 2147483647 and n % 1 == 0 end
function HB.EntityHandle(n) return HB.Finite(n) and n ~= 0 and n % 1 == 0 end
function HB.String(s) return type(s) == 'string' and #s > 0 and #s <= 128 end
function HB.Source(s) return HB.Amount(s) and GetPlayerName(s) ~= nil end
function HB.Result(a,b) if a == true then return true end; return false, b or 'operation_failed' end
function HB.Job(job)
    if type(job) ~= 'table' or not job.name then return nil end
    local g = job.grade
    local level = type(g) == 'table' and g.level or g
    return { name = job.name, label = job.label or job.name, grade = tonumber(level) or 0,
        gradeLabel = type(g) == 'table' and g.name or job.grade_label,
        onDuty = job.onduty ~= false, isBoss = job.isboss == true or job.grade_name == 'boss' }
end
function HB.Providers()
    local result = {}
    for k in pairs(providers) do local p,e = HB.Provider(k); result[k] = p or ('unavailable:' .. tostring(e)) end
    return result
end
exports('GetProvider', HB.Provider)
exports('GetProviders', HB.Providers)
exports('GetVersion', function() return HB.Version end)
