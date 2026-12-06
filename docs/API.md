# API / Referencia de desarrollo

All examples use `local B = exports.huesito_bridge`. Call methods with `B:Name(...)`. Server and client exports are separate. Successful reads return a value; failed reads return `nil, errorCode`; mutations return `true` or `false, errorCode`. Void provider APIs (e.g. legacy ESX, keys, UI) may only confirm dispatch; check provider state where verification matters. A notification from server is dispatched, not acknowledged. Do not blindly retry failed mutations if a provider may already have committed them.

## Both / Ambos

- `GetVersion()` → string
- `GetProvider(category)` → string or nil, error. Categories match config keys exactly.
- `GetProviders()` → map of category → selected provider or unavailable status. Custom adapter availability can differ between server and client.

## Server / Servidor

| Export | Arguments | Result |
|---|---|---|
| GetPlayerData | source | normalized character table |
| GetIdentifier | source | persistent character ID (license in standalone) |
| GetName | source | character name |
| GetJob / GetGang | source | normalized primary job/gang or nil |
| HasJob | source, name, minGrade?, requireDuty? | boolean |
| IsAdmin | source, policy? | boolean |
| GetJobs | none | sorted array of `{name,label,grades=[{grade,label}]}` or nil, error |
| GetMoney | source, account | number |
| AddMoney / RemoveMoney | source, account, amount, reason? | boolean, error? |
| GetItemCount | source, item, metadata? | number |
| HasItem | source, item, count?, metadata? | boolean |
| CanCarryItem / AddItem / RemoveItem | source, item, count, metadata? | boolean, error? |
| GiveKeys / RemoveKeys | source, serverVehicleEntityOrNil, plateOrNil | boolean, error? |
| Notify | source, data | boolean (dispatch only) |

Data shape: `{source, identifier, name, job, gang}`. Job/gang: `{name,label,grade,gradeLabel,onDuty,isBoss}`. A missing job/gang may be nil. ESX generally has no gang field; ESX jobs default to on-duty unless provider supplies `onduty=false`. HasJob checks only the primary job, not Qbox secondary jobs. For Qbox multi-job authorization implement the specific rule in the consumer. ESX `identifier` can include the character prefix; do not strip it. Identifier namespaces differ by framework; never change a live database's owner IDs merely by switching bridge framework.

Money uses positive whole units, capped at 2^31-1. `cash`, `bank` on all supported economy frameworks; `black_money` in ESX by default. Configure custom accounts explicitly; QB/Qbox black money may be an inventory item rather than an account. Unsupported accounts are rejected. Negative, zero, non-finite and fractional inputs are rejected. Never grant cash as a fallback for dirty money. ESX uses `tryRemoveAccountMoney` when present, otherwise a balance check + legacy removal. Consumer must handle transaction failure/rollback, concurrency and vehicle ownership. Inventory count follows same positive-integer rule; metadata filtering supported for ox_inventory, not QB/default ESX in this release. QB metadata is supported on AddItem only.

Keys: Qbox needs a live server vehicle entity; QB uses plate and current server exports. For net IDs use `NetworkGetEntityFromNetworkId(netId)` after verifying caller and server ownership. No client-triggerable server events for money/items/keys are registered. A server-only export does not secure a poorly validated consumer event.

## Client / Cliente

| Export | Arguments | Result |
|---|---|---|
| GetPlayerData / GetIdentifier / GetName / GetJob / GetGang | none | data / value or nil |
| Notify | string or `{title,description,type,duration,position,icon}` | boolean |
| GetFuel | vehicle entity | percentage 0–100 |
| SetFuel | vehicle entity, percentage | boolean |
| ShowTextUI | text, options? | boolean |
| HideTextUI | none | boolean |
| ProgressBar | ox_lib progress options, optional `circle=true` | boolean |
| AddBoxZone | `{coords,size,rotation?,debug?,options}` | bridge zone ID |
| RemoveZone | bridge zone ID | boolean |

Client data is **not authoritative**. Qbox reads through an ox_lib server callback (requesting player's data only); call from a yieldable thread/callback, not each frame. Fuel changes on networked vehicles require local network control. The bridge does not request control itself or store fuel. Save fuel in your garage resource and restore it after network control is established. TextUI and zones are tracked by invoking resource, and cleaned on resource stop (best effort). After target provider or bridge restart, consumers must re-register their zones. Other scripts using ox_lib directly can still contend for TextUI/progress UI. Target callbacks are UI hints, never server permissions.

```lua
local B = exports.huesito_bridge
local zoneId, err = B:AddBoxZone({
    coords = vec3(215.0,-810.0,30.0), size = vec3(2,2,2), rotation = 0,
    options = {{label='Open garage', icon='fa-solid fa-car', distance=2,
        onSelect=function(data) print('Garage selected', data.entity) end}}
})
-- B:RemoveZone(zoneId)
```

Target options: label, icon, distance, onSelect(data), optional canInteract(entity,distance). For portability use only `data.entity`; extra callback data differs. Job filters should use consumer's local UI cache, with server revalidation on action. Box zones only in v1.0.0.

```lua
local done, reason = B:ProgressBar({duration=2500,label='Working...',canCancel=true,disable={move=true,car=true,combat=true}})
if not done then return end
```

## Custom adapters / Adaptadores personalizados

Set a category to `custom` and define the matching function table in the correct custom file. For shared categories (Framework, etc.), implement the relevant methods on both sides if needed. Use the public export argument order except for `Inventory.GetItemCount(src,item,nil,metadata)` (internal common signature) and `Target.AddBoxZone(data,uniqueName)` / `Target.RemoveZone(providerHandle)`. `Framework.GetMoney` receives optional trailing nil arguments. Custom framework methods include `GetPlayerData`, `IsAdmin`, `GetMoney`, `AddMoney`, `RemoveMoney`; derived fields are computed from normalized data. Custom UI mutations must return true on success; custom zone creation returns provider handle. Custom adapters are trusted Lua code and can bypass internal provider restrictions; implement validations appropriately.

```lua
-- config.lua: Config.Notification = 'custom'
-- client/custom.lua
HB.Custom.Notification = {
    Notify = function(data)
        exports.my_notify:Show(data.description)
        return true
    end
}
```

Use `Config.Debug = true` to log provider exceptions while troubleshooting. Stable error examples: `provider_unavailable`, `invalid_provider`, `provider_error`, `invalid_player`, `unsupported_account`, `insufficient_funds`, `invalid_amount`, `unsupported_operation`, `operation_failed`. Provider-specific error strings may also be returned. Do not expose raw errors to clients as sensitive details.

## Lifecycle / Ciclo de personaje (v1.1.0)

Local server event `huesito_bridge:server:playerChanged` receives source on ESX load/job change and QB/Qbox job change. Local client events `huesito_bridge:client:playerChanged` (character load) and `huesito_bridge:client:playerUnloaded` (logout) are UI/sync hints. Consumers should request initial state on resource start and after character load. Always re-read server player data and permissions; do not trust the client. `IsAdmin(source, policy)` accepts `{Ace, ESXGroups, QBPermissions}`; if omitted it uses Config.Admin. Qbox checks ACE, not job grades. Custom GetJobs must return a framework-style job map keyed by name. Custom lifecycle adapters may emit the corresponding local events.
