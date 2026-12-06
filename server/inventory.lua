local function itemOp(method,src,item,count,metadata)
    if not HB.Source(src) then return nil,'invalid_player' end
    if not HB.String(item) then return nil,'invalid_item' end
    if method~='GetItemCount' and not HB.Amount(count) then return nil,'invalid_amount' end
    if metadata~=nil and type(metadata)~='table' then return nil,'invalid_metadata' end
    local p,e=HB.Provider('Inventory'); if not p then return nil,e end
    if p=='custom' then return HB.RunCustom('Inventory',method,src,item,count,metadata) end
    if p=='ox_inventory' then
        local ox=exports.ox_inventory
        if method=='GetItemCount' then return ox:GetItemCount(src,item,metadata,metadata~=nil) end
        if method=='CanCarryItem' then return ox:CanCarryItem(src,item,count,metadata) end
        if method=='AddItem' then return ox:AddItem(src,item,count,metadata) end
        return ox:RemoveItem(src,item,count,metadata,nil,false,metadata~=nil)
    end
    if p=='qb-inventory' then
        local inv=exports['qb-inventory']
        if metadata and method~='AddItem' then return nil,'metadata_filter_unsupported' end
        if method=='GetItemCount' then return inv:GetItemCount(src,item) end
        if method=='CanCarryItem' then return inv:CanAddItem(src,item,count) end
        if method=='AddItem' then return inv:AddItem(src,item,count,false,metadata or false,'huesito_bridge') end
        return inv:RemoveItem(src,item,count,false,'huesito_bridge')
    end
    if p=='esx' then
        if metadata then return nil,'metadata_unsupported' end
        local x=HB.Player(src,'esx'); if not x then return nil,'player_not_loaded' end
        local entry=x.getInventoryItem(item); if not entry then return nil,'invalid_item' end
        if method=='GetItemCount' then return entry.count end
        if method=='CanCarryItem' then return x.canCarryItem(item,count) end
        if method=='AddItem' then
            if not x.canCarryItem(item,count) then return false,'inventory_full' end
            return x.addInventoryItem(item,count)~=false
        end
        if entry.count<count then return false,'not_enough_items' end
        return x.removeInventoryItem(item,count)~=false
    end
    return nil,'unsupported_inventory'
end
exports('GetItemCount',function(src,item,metadata) return HB.Call('Inventory','GetItemCount',itemOp,'GetItemCount',src,item,nil,metadata) end)
exports('HasItem',function(src,item,count,metadata)
    count=count or 1; if not HB.Amount(count) then return false end
    local n=HB.Call('Inventory','GetItemCount',itemOp,'GetItemCount',src,item,nil,metadata)
    return type(n)=='number' and n>=count
end)
for _, method in ipairs({'CanCarryItem','AddItem','RemoveItem'}) do
    exports(method,function(...) return HB.Result(HB.Call('Inventory',method,itemOp,method,...)) end)
end
