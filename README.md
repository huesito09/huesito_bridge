# Huesito Bridge · v1.1.0

**Huesito Dev — Unified FiveM compatibility layer**

Free, open-source (MIT), no escrow, no external HTTP requests, no database, no UI/NUI, no continuous polling loops. Lua 5.4 / current FXServer artifacts. `ox_lib` is required, regardless of notification preference.

## Install / Instalación

1. Extract `huesito_bridge` into your server's `resources` directory. Do not rename the folder.
2. Install/start your framework, `ox_lib`, and the optional integrations you actually use.
3. Start the bridge before scripts that depend on it. Add `dependency 'huesito_bridge'` to the consumer's manifest.
4. Configure `config.lua`. `auto` picks the first running provider in priority order; choose explicitly if multiple providers run. Restart the bridge **and its consumers** after changes. No SQL import.

```cfg
# Keep your normal framework and inventory start order.
ensure ox_lib
# ensure es_extended OR qb-core OR qbx_core (not all three)
# ensure installed inventory, target, fuel and keys resources here
ensure huesito_bridge
# ensure your consumer resource after it is installed
```

`huesitobridge` in the server console prints detected providers. `/huesitobridge` is also available to authorized players (client F8 console). For Qbox/standalone admins use ACE, e.g. `add_ace group.admin huesito.admin allow` and assign principals appropriately. ESX group and QB permissions are configurable.

## Compatibility

| Module | Built-in providers |
|---|---|
| Framework | ESX Legacy, QBCore, Qbox (native server exports), standalone limited identity |
| Inventory | ox_inventory, qb-inventory, ESX default inventory |
| Notifications | ox_lib, esx_notify, QB Notify, GTA native |
| Target | ox_target, qb-target (box zones) |
| Fuel | ox_fuel state bag, LegacyFuel, ps-fuel, qb-fuel, native |
| Vehicle keys | qbx_vehiclekeys (entity), qb-vehiclekeys (server export, plate) |
| TextUI / progress | ox_lib |
| Permissions | ACE, ESX groups, QB permissions |

Every module allows a custom adapter via `server/custom.lua` or `client/custom.lua`. Dispatch, Discord logging, society banking, QS/okok and other vendor-specific integrations are **not built in** in v1.1.0. Do not select a provider not listed in config without adding an adapter. Older forks can have different export signatures.

### Quick example

```lua
-- server-side: source must come from a trusted context, amount from server logic.
local bridge = exports.huesito_bridge
local ok, err = bridge:RemoveMoney(source, 'bank', 500, 'garage_transfer')
if not ok then return end
bridge:Notify(source, {title='Garage', description='Transfer fee paid', type='success'})
```

```lua
-- client-side
exports.huesito_bridge:Notify({description='Welcome', type='success'})
```

### Español

Capa de compatibilidad independiente, gratuita y editable. Instala `ox_lib` y los recursos que quieras utilizar, inicia el bridge antes de tus scripts y configura `config.lua`. Para utilizar ESX Notify en lugar de ox_lib, selecciona `Config.Notification = 'esx_notify'`. `Config.Locale = 'es'` cambia el encabezado de diagnóstico. Las notificaciones las redacta el script consumidor en su propio idioma. Los scripts existentes no pasan a usar el bridge automáticamente: deben integrar sus exports.

El Bridge no es un garage, inventario, sistema de dispatch ni sistema de llaves por sí mismo. No crea tablas ni modifica la base de datos directamente. Las operaciones de dinero, ítems y llaves solo tienen exports del servidor. Los scripts consumidores siguen siendo responsables de permisos, propiedad de vehículos, precios, distancias, control de duplicación y transacciones. Nunca confiar en los datos del cliente para esas operaciones. Qbox client character data uses a read-only callback for the requesting player; do not call it in a per-frame loop.

## Documentation / Documentación

- `docs/API.md`: exports, return contract, examples, adapter signatures.
- `docs/TESTING.md`: validation status and live test checklist.
- `LICENSE`: MIT.
- `CHANGELOG.md`: release notes.

References used for API design: [ESX xPlayer](https://docs.esx-framework.org/en/esx_core/es_extended/server/xplayer), [Qbox server exports](https://docs.qbox.re/resources/qbx_core/exports/server), [Qbox migration](https://docs.qbox.re/migrating/converting-resources), [ox_inventory](https://overextended.dev/ox_inventory/Functions/Server), [ox_target](https://overextended.dev/ox_target/Functions/Client), [qb-inventory](https://docs.qbcore.org/qbcore-documentation/qbcore-resources/qb-inventory), [qb-vehiclekeys](https://github.com/qbcore-framework/qb-vehiclekeys), [qbx_vehiclekeys](https://github.com/Qbox-project/qbx_vehiclekeys).
