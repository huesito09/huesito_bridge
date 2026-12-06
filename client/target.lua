local zones,serial={},0
local function remove(z)
    if z.provider=='custom' then return HB.RunCustom('Target','RemoveZone',z.handle) end
    if z.provider=='ox_target' then exports.ox_target:removeZone(z.handle) else exports['qb-target']:RemoveZone(z.handle) end
    return true
end
local function add(data,owner)
    if type(data)~='table' or not data.coords or not data.size or type(data.options)~='table' or #data.options==0 then return nil,'invalid_zone' end
    local p,e=HB.Provider('Target'); if not p then return nil,e end
    if p=='none' then return nil,'unsupported_target' end
    serial=serial+1
    local id=('%s:%s:%d'):format(GetCurrentResourceName(),owner,serial)
    local options={}; local maxDistance=0
    for i,o in ipairs(data.options) do
        if type(o)~='table' or type(o.label)~='string' or type(o.onSelect)~='function' then return nil,'invalid_target_option' end
        local distance=tonumber(o.distance) or 2.0; if not HB.Finite(distance) or distance<=0 then return nil,'invalid_distance' end
        maxDistance=math.max(maxDistance,distance)
        local cb=o.onSelect; local can=o.canInteract
        if p=='qb-target' then
            options[i]={label=o.label,icon=o.icon,action=function(entity) cb({entity=entity}) end,canInteract=can and function(entity,distance) return can(entity,distance) end or nil, distance=distance}
        else
            options[i]={name=id..':'..i,label=o.label,icon=o.icon,onSelect=cb,canInteract=can,distance=distance}
        end
    end
    local handle
    if p=='custom' then handle,e=HB.RunCustom('Target','AddBoxZone',data,id); if handle==nil or handle==false then return nil,e or 'operation_failed' end
    elseif p=='ox_target' then
        handle=exports.ox_target:addBoxZone({name=id,coords=data.coords,size=data.size,rotation=data.rotation or 0,debug=data.debug==true,options=options})
        if not handle then return nil,'operation_failed' end
    elseif p=='qb-target' then
        local c,s=data.coords,data.size
        exports['qb-target']:AddBoxZone(id,c,s.x,s.y,{name=id,heading=data.rotation or 0,debugPoly=data.debug==true,minZ=c.z-s.z/2,maxZ=c.z+s.z/2},{options=options,distance=maxDistance})
        handle=id
    end
    zones[id]={owner=owner,provider=p,handle=handle}; return id
end
exports('AddBoxZone',function(data) local owner=GetInvokingResource() or GetCurrentResourceName(); return HB.Call('Target','AddBoxZone',add,data,owner) end)
exports('RemoveZone',function(id)
    local z=zones[id]; if not z or z.owner~=(GetInvokingResource() or GetCurrentResourceName()) then return false,'zone_not_owned' end
    local ok,e=HB.Result(HB.Call('Target','RemoveZone',remove,z)); if ok then zones[id]=nil end; return ok,e
end)
AddEventHandler('onClientResourceStop',function(resource)
    for id,z in pairs(zones) do
        if z.owner==resource or resource==GetCurrentResourceName() then HB.Call('Target','RemoveZone',remove,z); zones[id]=nil
        elseif (z.provider==resource) then zones[id]=nil end
    end
end)
