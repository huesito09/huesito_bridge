# Test report / Informe de pruebas

## Local validation
- Lua 5.4 syntax check: 15 Lua files (including manifest and two test scripts).
- 34 server mock assertions passed: ESX/QB/Qbox selection, player identifiers, job/grade/duty, admin, balance, invalid/negative/fractional amounts, insufficient money, inventory capacity/count/metadata, provider error handling and strict/manual/custom/standalone selection.
- 15 client mock assertions passed: ox_lib and esx_notify routing, missing provider, fuel clamping and control, TextUI ownership, progress, target ownership and Qbox client read callback.
- These are simulated APIs, not an actual FXServer run or performance benchmark. Provider variants, native behavior and live integration still need testing. No resmon figure is claimed.

Run locally from the resource directory using a Lua 5.4 interpreter:

```sh
lua5.4 tests/server_mock.lua
lua5.4 tests/client_mock.lua
```

## Live checklist / Pruebas en FiveM
1. Start ox_lib, the framework and installed providers, then `ensure huesito_bridge`. Check console for errors and run `huesitobridge`.
2. Test with a development character. Verify identifier, job, admin status, balance; attempt a successful charge and an insufficient-funds charge; verify actual balances. Test item addition/removal with a known item and metadata where supported.
3. Choose `esx_notify` and `ox_lib` separately, restart bridge and consumers, test notifications. Verify cancellation of progress bar and removal of TextUI when the consumer stops.
4. Test fuel read/write on a networked vehicle with valid local network control. Confirm that the active fuel resource retains the value.
5. Test server key grants/removals on a vehicle you own; Qbox needs the server entity, QB needs its plate. Confirm actual provider state and lock behavior. Older forks may need custom adapters.
6. Register and remove a test target box zone. Restart target/consumer and verify zone recreation/cleanup. Check no duplicate zones remain.
7. Repeat on separate ESX, QBCore and Qbox development servers. Do not deploy to a production economy until tested. Use resmon in the client and server profiler to measure actual overhead.
8. Consumers must verify authoritative ownership, permission, proximity and transaction/duplication constraints before using mutation exports. Test these in the consumer script itself.
