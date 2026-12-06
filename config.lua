Config = {}
-- auto selects the first running resource in the priority lists below.
-- Manual selections are strict; an unavailable provider will not silently switch.
Config.Framework = 'auto' -- esx | qbcore | qbox | standalone | custom
Config.Inventory = 'auto' -- ox_inventory | qb-inventory | esx | none | custom
Config.Notification = 'auto' -- ox_lib | esx_notify | qbcore | native | custom
Config.Target = 'auto' -- ox_target | qb-target | none | custom
Config.Fuel = 'auto' -- ox_fuel | LegacyFuel | ps-fuel | qb-fuel | native | custom
Config.VehicleKeys = 'auto' -- qbx_vehiclekeys | qb-vehiclekeys | none | custom
Config.TextUI = 'ox_lib' -- ox_lib | none | custom
Config.ProgressBar = 'ox_lib' -- ox_lib | none | custom
Config.Locale = 'en' -- en | es (diagnostics)
Config.Debug = false
Config.Admin = { Ace = 'huesito.admin', ESXGroups = { admin = true, superadmin = true }, QBPermissions = { 'admin', 'god' } }
-- Never automatically convert dirty money to legitimate money.
Config.MoneyAccounts = {
    esx = { cash = 'money', bank = 'bank', black_money = 'black_money' },
    qbcore = { cash = 'cash', bank = 'bank' },
    qbox = { cash = 'cash', bank = 'bank' }
}
