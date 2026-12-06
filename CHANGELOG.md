# Changelog
## 1.1.0 — Blips integration
- Added normalized GetJobs catalog and per-resource IsAdmin policy.
- Added event-driven lifecycle adapters for ESX, QBCore and Qbox.
- Existing exports and default permissions remain compatible.
- No changes to inventory, money, keys, or vehicle APIs.

## 1.0.0 — Initial release candidate
- Shared export API, auto detection and strict manual provider selection.
- ESX, QB, Qbox, limited standalone, and custom extension hooks.
- Inventory, notifications, keys, fuel, target zones, text UI, progress, permissions.
- Console diagnostics and bilingual installation instructions.
- No background polling, SQL, HTTP requests or client-authorized mutations.
- Lua validation and simulated tests; live FXServer integration testing still required.
