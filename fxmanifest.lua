fx_version 'cerulean'
game 'gta5'
author 'Huesito Dev'
description 'Modular compatibility bridge for FiveM'
version '1.1.0'
dependency 'ox_lib'
shared_scripts { '@ox_lib/init.lua', 'config.lua', 'shared/core.lua' }
server_scripts { 'server/custom.lua', 'server/framework.lua', 'server/inventory.lua', 'server/vehiclekeys.lua', 'server/main.lua', 'server/lifecycle.lua' }
client_scripts { 'client/custom.lua', 'client/framework.lua', 'client/ui.lua', 'client/fuel.lua', 'client/target.lua', 'client/lifecycle.lua' }
