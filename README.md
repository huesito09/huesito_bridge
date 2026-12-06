# HUESITO Bridge · v1.1.0

**Huesito Dev — Unified FiveM Compatibility Layer** 

![ESX](https://img.shields.io/badge/ESX-Verified-brightgreen)
![QBCore](https://img.shields.io/badge/QBCore-Verified-brightgreen)
![Qbox](https://img.shields.io/badge/Qbox-Verified-brightgreen)
![Performance](https://img.shields.io/badge/Idle-0.00%20ms-brightgreen)
![Release](https://img.shields.io/badge/Release-Stable-brightgreen)
![Version](https://img.shields.io/badge/Version-1.1.0-orange)
![License](https://img.shields.io/badge/License-MIT-orange)
![Open Source](https://img.shields.io/badge/Open%20Source-FREE-brightgreen)

HUESITO Bridge is the official compatibility layer developed by HUESITO Dev to simplify resource development and integration across multiple FiveM frameworks.

Free, open-source (MIT), no escrow, no external HTTP requests, no database, no UI/NUI, no continuous polling loops. Lua 5.4 / current FXServer artifacts.

`ox_lib` is required, regardless of notification preference.

---

## Official Compatibility & Testing

HUESITO Bridge v1.1.0 and HUESITO Blips v1.8.0 have been successfully tested on live FiveM servers running ESX Legacy, QBCore and Qbox.

| Framework | Automatic Detection | Blips Integration | Status |
|---|---|---|---|
| ESX Legacy | ✅ | ✅ | Verified |
| QBCore | ✅ | ✅ | Verified |
| Qbox | ✅ | ✅ | Verified |

All three frameworks were tested using the same HUESITO Bridge source code, without framework-specific modifications.

**Testing completed:** December 6, 2026.

## Performance & Optimization

| Framework | HUESITO Bridge v1.1.0 | HUESITO Blips v1.8.0 |
|---|---|---|
| ESX Legacy | 0.00 ms | 0.00 ms |
| QBCore | 0.00 ms | 0.00 ms |
| Qbox | 0.00 ms | 0.00 ms |

Client-side idle resource usage measured using FiveM Resource Monitor (`resmon 1`).

Performance may vary depending on server configuration, active integrations and resource usage.

## Verified Resource Detection

The following providers were automatically detected during live server testing:

| Integration | ESX Legacy | QBCore | Qbox |
|---|---|---|---|
| Framework | esx | qbcore | qbox |
| Inventory | ox_inventory | qb-inventory | ox_inventory |
| Notifications | ox_lib | ox_lib | ox_lib |
| Target | ox_target | qb-target | ox_target |
| Fuel | ox_fuel | LegacyFuel | ox_fuel |
| Vehicle Keys | None | qb-vehiclekeys | qbx_vehiclekeys |
| ProgressBar | ox_lib | ox_lib | ox_lib |
| TextUI | ox_lib | ox_lib | ox_lib |

Framework detection and HUESITO Blips integration have been verified across all three frameworks.

Results apply to the tested server configurations. Individual optional adapter functions may require additional testing.

---

## Features

- ESX Legacy, QBCore and Qbox support.
- Automatic framework detection.
- Automatic resource provider detection.
- Modular compatibility architecture.
- Inventory integrations.
- Customizable notification systems.
- Target integrations.
- Fuel system integrations.
- Vehicle key integrations.
- Job management.
- Administrative permissions.
- TextUI and ProgressBar support.
- Custom adapter support.
- Lightweight, event-driven architecture.
- No continuous polling loops.
- No SQL installation required.
- No additional license verification.
- Fully editable source code.
- English and Spanish documentation.

---

## Download

**Current Version:** v1.1.0

**Release Status:** Stable

[Download HUESITO Bridge v1.1.0](https://github.com/huesito09/huesito_bridge/releases/download/v1.1.0/huesito_bridge_v1.1.0.zip)

[View All Releases](https://github.com/huesito09/huesito_bridge/releases)

---

## Requirements

### Required Dependencies

- FiveM server.
- Current FXServer artifacts.
- Lua 5.4.
- ox_lib.

### Supported Frameworks

- ESX Legacy.
- QBCore.
- Qbox.

Standalone mode provides limited identity functionality only. Framework-dependent operations require a supported framework.

Optional integrations depend on the resources installed on your server.

---

## Install / Instalación

1. Extract `huesito_bridge` into your server's `resources` directory. Do not rename the folder.
2. Install/start your framework, `ox_lib`, and the optional integrations you actually use.
3. Start the Bridge before scripts that depend on it. Add `dependency 'huesito_bridge'` to the consumer's manifest.
4. Configure `config.lua`. `auto` picks the first running provider in priority order; choose explicitly if multiple providers run.
5. Restart the Bridge **and its consumers** after configuration changes.
6. No SQL import is required.

```cfg
# Keep your normal framework and inventory start order.

ensure ox_lib

# ensure es_extended OR qb-core OR qbx_core (not all three)
# ensure installed inventory, target, fuel and keys resources here

ensure huesito_bridge

# ensure your consumer resource after it is installed
```

### HUESITO Blips Integration

HUESITO Blips v1.8.0 uses HUESITO Bridge as its compatibility dependency.

```cfg
ensure ox_lib
ensure huesito_bridge
ensure huesito_blips
```

Make sure your framework and other required dependencies are started before these resources.

---

## Commands & Diagnostics

Execute the following command from the server console:

```text
huesitobridge
```

Authorized players can also execute:

```text
/huesitobridge
```

The detected providers will be displayed in the client F8 console.

Example:

```text
[huesito_bridge] v1.1.0 | Active providers
Framework: qbox
Fuel: ox_fuel
Inventory: ox_inventory
Notification: ox_lib
ProgressBar: ox_lib
Target: ox_target
TextUI: ox_lib
VehicleKeys: qbx_vehiclekeys
```

For Qbox/standalone administrators, use ACE permissions and assign principals appropriately.

```cfg
add_ace group.admin huesito.admin allow
```

ESX group and QBCore permissions are configurable.

---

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

Every module allows a custom adapter via `server/custom.lua` or `client/custom.lua`.

Dispatch, Discord logging, society banking, QS/okok and other vendor-specific integrations are **not built in** in v1.1.0.

Do not select a provider not listed in config without adding an adapter. Older forks can have different export signatures.

---

## Developer Integration

Add HUESITO Bridge as a dependency in your resource's `fxmanifest.lua`.

```lua
dependency 'huesito_bridge'
```

### Quick Example — Server Side

```lua
-- source must come from a trusted context.
-- amount must come from server-side logic.

local bridge = exports.huesito_bridge

local ok, err = bridge:RemoveMoney(
    source,
    'bank',
    500,
    'garage_transfer'
)

if not ok then return end

bridge:Notify(source, {
    title = 'Garage',
    description = 'Transfer fee paid',
    type = 'success'
})
```

### Quick Example — Client Side

```lua
exports.huesito_bridge:Notify({
    description = 'Welcome',
    type = 'success'
})
```

### Security

HUESITO Bridge is not a garage, inventory, dispatch or vehicle key system by itself.

It does not create tables or modify the database directly.

Money, item and vehicle key operations are exposed through server-side exports only.

Consumer resources remain responsible for:

- Administrative permissions.
- Vehicle ownership validation.
- Server-side price validation.
- Distance validation.
- Duplication prevention.
- Transaction integrity.

Never trust client-provided data for sensitive operations.

Qbox client character data uses a read-only callback for the requesting player. Do not call it in a per-frame loop.

---

## Español

HUESITO Bridge es la capa de compatibilidad oficial de HUESITO Dev para FiveM.

Es un recurso independiente, gratuito, de código abierto y completamente editable, diseñado para facilitar la integración de scripts con diferentes frameworks.

### Compatibilidad Verificada

- ✅ ESX Legacy.
- ✅ QBCore.
- ✅ Qbox.

Los tres frameworks han sido probados en servidores reales de FiveM utilizando HUESITO Bridge v1.1.0 y HUESITO Blips v1.8.0.

### Rendimiento

| Framework | Bridge | Blips |
|---|---|---|
| ESX Legacy | 0.00 ms | 0.00 ms |
| QBCore | 0.00 ms | 0.00 ms |
| Qbox | 0.00 ms | 0.00 ms |

Consumo observado del lado del cliente en reposo mediante FiveM Resource Monitor.

Los resultados corresponden a las configuraciones probadas. Las integraciones opcionales pueden requerir pruebas adicionales.

### Configuración

Instala `ox_lib` y los recursos que quieras utilizar, inicia el Bridge antes de tus scripts y configura `config.lua`.

Para utilizar ESX Notify en lugar de ox_lib, selecciona:

```lua
Config.Notification = 'esx_notify'
```

Para cambiar el encabezado de diagnóstico a español:

```lua
Config.Locale = 'es'
```

Las notificaciones las redacta el script consumidor en su propio idioma.

Los scripts existentes no pasan a usar el Bridge automáticamente: deben integrar sus exports.

### Seguridad

El Bridge no es un garaje, inventario, sistema de dispatch ni sistema de llaves por sí mismo.

No crea tablas ni modifica la base de datos directamente.

Las operaciones de dinero, ítems y llaves solo tienen exports del servidor.

Los scripts consumidores siguen siendo responsables de permisos, propiedad de vehículos, precios, distancias, control de duplicación y transacciones.

Nunca confiar en los datos del cliente para esas operaciones.

Los datos del personaje de Qbox del lado del cliente utilizan un callback de solo lectura para el jugador solicitante. No debe ejecutarse en un bucle por fotograma.

---

## Documentation / Documentación

- [`docs/API.md`](docs/API.md): Exports, return contract, examples, adapter signatures.
- [`docs/TESTING.md`](docs/TESTING.md): Validation status and live test checklist.
- [`LICENSE`](LICENSE): MIT License.
- [`CHANGELOG.md`](CHANGELOG.md): Release notes.

### API References

References used for API design:

- [ESX xPlayer](https://docs.esx-framework.org/en/esx_core/es_extended/server/xplayer)
- [Qbox Server Exports](https://docs.qbox.re/resources/qbx_core/exports/server)
- [Qbox Migration](https://docs.qbox.re/migrating/converting-resources)
- [ox_inventory](https://overextended.dev/ox_inventory/Functions/Server)
- [ox_target](https://overextended.dev/ox_target/Functions/Client)
- [qb-inventory](https://docs.qbcore.org/qbcore-documentation/qbcore-resources/qb-inventory)
- [qb-vehiclekeys](https://github.com/qbcore-framework/qb-vehiclekeys)
- [qbx_vehiclekeys](https://github.com/Qbox-project/qbx_vehiclekeys)

---

## License

HUESITO Bridge is licensed under the MIT License.

Free to use, modify and distribute under the terms of the license.

Copyright (c) 2026 Huesito Dev.

See [LICENSE](LICENSE) for more information.

---

## HUESITO Dev

HUESITO Bridge is the foundation of the HUESITO Dev resource ecosystem.

Designed to simplify development, improve compatibility and provide a consistent integration experience across supported FiveM frameworks.

**Free & Open Source.**

**Developed by HUESITO Dev.**

[GitHub](https://github.com/huesito09) · [Releases](https://github.com/huesito09/huesito_bridge/releases)

---

**HUESITO DEV — Built for Developers. Designed for Compatibility.**
