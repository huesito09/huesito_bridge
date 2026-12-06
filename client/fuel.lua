local function fuel(method,vehicle,amount)
    if not HB.EntityHandle(vehicle) or not DoesEntityExist(vehicle) or GetEntityType(vehicle)~=2 then return nil,'invalid_vehicle' end
    if method=='SetFuel' and not HB.Finite(amount) then return nil,'invalid_amount' end
    local p,e=HB.Provider('Fuel'); if not p then return nil,e end
    if method=='SetFuel' then amount=math.max(0,math.min(100,amount)) end
    if p=='custom' then return HB.RunCustom('Fuel',method,vehicle,amount) end
    if method=='GetFuel' then
        local n
        if p=='ox_fuel' then n=Entity(vehicle).state.fuel; if n==nil then n=GetVehicleFuelLevel(vehicle) end
        elseif p=='native' then n=GetVehicleFuelLevel(vehicle)
        else n=exports[p]:GetFuel(vehicle) end
        if not HB.Finite(n) then return nil,'invalid_fuel_result' end
        return math.max(0,math.min(100,n))
    end
    if NetworkGetEntityIsNetworked(vehicle) and not NetworkHasControlOfEntity(vehicle) then return false,'no_network_control' end
    if p=='ox_fuel' then Entity(vehicle).state:set('fuel',amount,true); SetVehicleFuelLevel(vehicle,amount)
    elseif p=='native' then SetVehicleFuelLevel(vehicle,amount)
    else local result=exports[p]:SetFuel(vehicle,amount); if result==false then return false,'operation_failed' end end
    return true
end
exports('GetFuel',function(vehicle) return HB.Call('Fuel','GetFuel',fuel,'GetFuel',vehicle) end)
exports('SetFuel',function(vehicle,amount) return HB.Result(HB.Call('Fuel','SetFuel',fuel,'SetFuel',vehicle,amount)) end)
