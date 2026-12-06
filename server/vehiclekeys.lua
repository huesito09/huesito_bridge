local function keyOp(method,src,entity,plate)
    if not HB.Source(src) then return nil,'invalid_player' end
    local p,e=HB.Provider('VehicleKeys'); if not p then return nil,e end
    if entity~=nil and (not HB.EntityHandle(entity) or not DoesEntityExist(entity) or GetEntityType(entity)~=2) then return nil,'invalid_vehicle' end
    if entity then
        local actual=GetVehicleNumberPlateText(entity)
        if type(actual)~='string' then return nil,'invalid_plate' end
        if plate and (type(plate)~='string' or plate:match('^%s*(.-)%s*$')~=actual:match('^%s*(.-)%s*$')) then return nil,'plate_mismatch' end
        plate=actual
    end
    if not HB.String(plate) then return nil,'invalid_plate' end
    plate=plate:match('^%s*(.-)%s*$'); if #plate==0 then return nil,'invalid_plate' end
    if p=='custom' then return HB.RunCustom('VehicleKeys',method,src,entity,plate) end
    local result
    if p=='qbx_vehiclekeys' then
        if not entity then return nil,'vehicle_entity_required' end
        if method=='GiveKeys' then result=exports.qbx_vehiclekeys:GiveKeys(src,entity) else result=exports.qbx_vehiclekeys:RemoveKeys(src,entity) end
    elseif p=='qb-vehiclekeys' then
        if method=='GiveKeys' then result=exports['qb-vehiclekeys']:GiveKeys(src,plate) else result=exports['qb-vehiclekeys']:RemoveKeys(src,plate) end
    else return nil,'unsupported_vehiclekeys' end
    -- Providers can return void; this means dispatched, not independently verified.
    return result~=false
end
for _, method in ipairs({'GiveKeys','RemoveKeys'}) do
    exports(method,function(...) return HB.Result(HB.Call('VehicleKeys',method,keyOp,method,...)) end)
end
