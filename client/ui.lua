local function notify(data)
    if type(data)=='string' then data={description=data} end
    if type(data)~='table' then return false,'invalid_arguments' end
    local text=data.description or data.message or data.title
    if type(text)~='string' or #text==0 then return false,'invalid_message' end
    local kind=({success='success',error='error',warning='warning',info='inform',inform='inform'})[data.type] or 'inform'
    local duration=HB.Finite(data.duration) and math.floor(math.max(500,math.min(data.duration,30000))) or 5000
    local d={title=type(data.title)=='string' and data.title or nil,description=text,type=kind,duration=duration,position=data.position,icon=data.icon}
    local p,e=HB.Provider('Notification'); if not p then return false,e end
    if p=='custom' then return HB.RunCustom('Notification','Notify',d) end
    if p=='ox_lib' then lib.notify(d)
    elseif p=='esx_notify' then exports.esx_notify:Notify(kind=='inform' and 'info' or kind,duration,text,d.title)
    elseif p=='qbcore' then exports['qb-core']:GetCoreObject().Functions.Notify(text,kind=='inform' and 'primary' or kind,duration)
    elseif p=='native' then BeginTextCommandThefeedPost('STRING'); AddTextComponentSubstringPlayerName(text); EndTextCommandThefeedPostTicker(false,false)
    else return false,'unsupported_notification' end
    return true
end
local function doNotify(data) return HB.Result(HB.Call('Notification','Notify',notify,data)) end
exports('Notify',doNotify)
RegisterNetEvent('huesito_bridge:client:notify',function(data) if source~=65535 then return end; doNotify(data) end)
RegisterNetEvent('huesito_bridge:client:diagnostics',function(msg) if source~=65535 then return end; print(msg); doNotify({description='Bridge diagnostics: F8',type='inform'}) end)
local textOwner
local function showText(text,options)
    if type(text)~='string' or #text==0 then return false,'invalid_message' end
    local p,e=HB.Provider('TextUI'); if not p then return false,e end
    if p=='custom' then return HB.RunCustom('TextUI','ShowTextUI',text,options) end
    if p~='ox_lib' then return false,'unsupported_textui' end
    lib.showTextUI(text,options); return true
end
local function hideText()
    local p,e=HB.Provider('TextUI'); if not p then return false,e end
    if p=='custom' then return HB.RunCustom('TextUI','HideTextUI') end
    if p~='ox_lib' then return false,'unsupported_textui' end
    lib.hideTextUI(); return true
end
exports('ShowTextUI',function(text,options)
    local owner=GetInvokingResource() or GetCurrentResourceName()
    if textOwner and textOwner~=owner then return false,'textui_busy' end
    local ok,e=HB.Result(HB.Call('TextUI','ShowTextUI',showText,text,options)); if ok then textOwner=owner end; return ok,e
end)
exports('HideTextUI',function()
    local owner=GetInvokingResource() or GetCurrentResourceName()
    if textOwner~=owner then return false,'not_textui_owner' end
    local ok,e=HB.Result(HB.Call('TextUI','HideTextUI',hideText)); if ok then textOwner=nil end; return ok,e
end)
AddEventHandler('onClientResourceStop',function(r) if textOwner and (r==textOwner or r==GetCurrentResourceName()) then HB.Call('TextUI','HideTextUI',hideText); textOwner=nil end end)
exports('ProgressBar',function(options)
    if type(options)~='table' or not HB.Amount(options.duration) or options.duration>3600000 then return false,'invalid_arguments' end
    local p,e=HB.Provider('ProgressBar'); if not p then return false,e end
    if p=='custom' then return HB.Result(HB.RunCustom('ProgressBar','ProgressBar',options)) end
    if p~='ox_lib' then return false,'unsupported_progressbar' end
    return HB.Result(HB.Call('ProgressBar','ProgressBar',function() if lib.progressActive() then return false,'progress_busy' end; if options.circle then return lib.progressCircle(options) end; return lib.progressBar(options) end))
end)
