# HUESITO Bridge — Official Testing Report

**Version:** v1.1.0
**Developer:** HUESITO Dev
**Testing completed:** December 6, 2026
**Release status:** Stable — Tested configurations

![ESX](https://img.shields.io/badge/ESX-Verified-brightgreen)
![QBCore](https://img.shields.io/badge/QBCore-Verified-brightgreen)
![Qbox](https://img.shields.io/badge/Qbox-Verified-brightgreen)
![Performance](https://img.shields.io/badge/Idle-0.00%20ms-brightgreen)

---

## 1. Testing Overview

HUESITO Bridge v1.1.0 and HUESITO Blips v1.8.0
have been successfully tested in FiveM environments
running ESX Legacy, QBCore and Qbox.

The same resource code was used across all three
frameworks without framework-specific modifications.

## 2. Framework Verification

| Framework | Environment | Status |
|---|---|---|
| ESX Legacy | Hosted FiveM server | Verified |
| QBCore | Local development server | Verified |
| Qbox | Local development server | Verified |

### Verified functionality

- Resource startup.
- Automatic framework detection.
- Automatic provider detection.
- Administrative access.
- HUESITO Blips integration.
- Client-side idle performance.

## 3. Performance Results

| Framework | HUESITO Bridge | HUESITO Blips |
|---|---|---|
| ESX Legacy | 0.00 ms | 0.00 ms |
| QBCore | 0.00 ms | 0.00 ms |
| Qbox | 0.00 ms | 0.00 ms |

### Measurement method

FiveM Resource Monitor:

```text
resmon 1
```

Measurements were taken client-side while the
resources were idle.

These values represent observed results during
testing, not guaranteed performance under every
server configuration or workload.

Server-side profiling and load testing are separate
validation procedures.

## 4. Automatic Provider Detection

| Provider | ESX Legacy | QBCore | Qbox |
|---|---|---|---|
| Framework | esx | qbcore | qbox |
| Inventory | ox_inventory | qb-inventory | ox_inventory |
| Notifications | ox_lib | ox_lib | ox_lib |
| Target | ox_target | qb-target | ox_target |
| Fuel | ox_fuel | LegacyFuel | ox_fuel |
| Vehicle Keys | None | qb-vehiclekeys | qbx_vehiclekeys |
| TextUI | ox_lib | ox_lib | ox_lib |
| ProgressBar | ox_lib | ox_lib | ox_lib |

Automatic provider detection was successfully
verified in all three environments.

Detection of a provider does not constitute
complete functional testing of every export
offered by that provider.

## 5. HUESITO Blips Integration

**Resource version:** v1.8.0

| Framework | Integration status |
|---|---|
| ESX Legacy | Verified |
| QBCore | Verified |
| Qbox | Verified |

HUESITO Blips was successfully tested with
HUESITO Bridge on all three supported frameworks.

The integration provides a shared compatibility
layer for framework detection, administrative
permissions, jobs and notifications.

## 6. Automated Validation

The original automated validation report recorded:

- 15 Lua files checked for syntax.
- 34 successful server mock assertions.
- 15 successful client mock assertions.
- 49 successful mock assertions in total.

### Server validation coverage

- Framework and provider selection.
- Player identity and job information.
- Administrative permissions.
- Money and inventory operations.
- Invalid input and provider failure handling.
- Custom and standalone adapters.

### Client validation coverage

- Notification routing.
- Fuel validation.
- TextUI and progress handling.
- Target zone ownership.
- Qbox character data callback.

These figures describe the original mock test
baseline and are retained for historical reference.

Mock tests do not replace actual FiveM testing.

### Running the tests

From the resource directory, using Lua 5.4:

```sh
lua5.4 tests/server_mock.lua
lua5.4 tests/client_mock.lua
```

## 7. Development Environments

HUESITO Dev maintains separate FiveM environments
for framework compatibility testing.

### ESX Legacy

- Hosted FiveM server.
- ESX Legacy framework.
- ox_inventory.
- ox_target.
- ox_lib.

### QBCore

- Local FXServer development environment.
- QBCore framework.
- qb-inventory.
- qb-target.
- LegacyFuel.
- qb-vehiclekeys.
- ox_lib.

### Qbox

- Local FXServer development environment.
- Qbox framework.
- ox_inventory.
- ox_target.
- ox_fuel.
- qbx_vehiclekeys.
- ox_lib.

Independent development environments allow
compatibility testing without affecting production
servers or player data.

## 8. Live Regression Checklist

Repeat these checks when updating the Bridge,
its consumers or supported providers.

### Core compatibility

- [ ] Resource startup without errors.
- [ ] Correct framework detection.
- [ ] Correct provider selection.
- [ ] Player identity and job information.
- [ ] Administrative permission checks.
- [ ] Unauthorized access prevention.

### Money and inventory

- [ ] Successful and insufficient-funds payments.
- [ ] Actual balance verification.
- [ ] Item addition and removal.
- [ ] Inventory capacity and metadata.
- [ ] Invalid input rejection.

### Notifications and interface utilities

- [ ] ox_lib notifications.
- [ ] esx_notify notifications.
- [ ] QB notifications.
- [ ] Progress cancellation.
- [ ] TextUI cleanup.

### Vehicle integrations

- [ ] Fuel reading and persistence.
- [ ] Vehicle key grants and removals.
- [ ] Network entity validation.
- [ ] Provider-specific vehicle behavior.

### Target integrations

- [ ] Box zone registration.
- [ ] Zone removal.
- [ ] Resource restart cleanup.
- [ ] Duplicate zone prevention.

### Performance

- [ ] Client-side idle resource usage.
- [ ] Active resource usage.
- [ ] Server-side profiler measurements.
- [ ] Repeated operation testing.

## 9. Security & Validation

Consumer resources remain responsible for
authoritative validation of:

- Player permissions.
- Vehicle ownership.
- Transaction amounts.
- Player proximity.
- Item ownership.
- Duplication prevention.
- Transaction integrity.

Sensitive operations must be validated server-side.

Never trust client-provided data for money,
inventory or vehicle ownership operations.

## 10. Known Limitations

- Optional adapters require individual testing.
- Provider forks may use different export signatures.
- Standalone mode provides limited identity support.
- Resource detection does not guarantee every
  optional provider function has been validated.
- Performance may vary between environments.
- ox_lib is required.

## 11. Final Testing Status

| Validation | Status |
|---|---|
| ESX Legacy live testing | Passed |
| QBCore live testing | Passed |
| Qbox live testing | Passed |
| Automatic framework detection | Passed |
| HUESITO Blips integration | Passed |
| Idle resource measurements | Passed |
| Original simulated tests | Passed |
| All optional adapter operations | Additional testing required |
| Server load testing | Additional testing required |

HUESITO Bridge v1.1.0 is considered stable for
the tested configurations and verified functionality.

---

## Español — Informe de pruebas

HUESITO Bridge v1.1.0 y HUESITO Blips v1.8.0
han sido probados satisfactoriamente en entornos
reales de FiveM con ESX Legacy, QBCore y Qbox.

### Resultados

- ESX Legacy: verificado.
- QBCore: verificado.
- Qbox: verificado.
- Detección automática: verificada.
- Integración con Blips Creator: verificada.
- Consumo observado en reposo: 0.00 ms.

Las pruebas se realizaron utilizando el mismo código
del Bridge en los tres frameworks, sin modificaciones
específicas para cada uno.

Los resultados corresponden a las configuraciones
probadas. Las integraciones opcionales pueden
requerir pruebas individuales adicionales.

El consumo fue medido del lado del cliente mediante
FiveM Resource Monitor.

---

## Official Resources

- [GitHub](https://github.com/huesito09/huesito_bridge)
- [Releases](https://github.com/huesito09/huesito_bridge/releases)
- [API Documentation](API.md)
- [README](../README.md)
- [MIT License](../LICENSE)

---

**HUESITO DEV**

**Free & Open Source**

**Built for Developers. Designed for Compatibility.**
