--!nonstrict
local ServerScriptService = game:GetService("ServerScriptService")

local Cmdr = require(ServerScriptService.ServerPackages.Cmdr)
local EconomyService = require(ServerScriptService.server.features.economy.EconomyService)
local EnemyService = require(ServerScriptService.server.features.enemy.EnemyService)
local GamemodeService = require(ServerScriptService.server.features.gamemode.GamemodeService)
local PlacementService = require(ServerScriptService.server.features.placement.PlacementService)
local TowerService = require(ServerScriptService.server.features.towers.TowerService)

EconomyService.Init()
EnemyService.Init()
GamemodeService.Init()
PlacementService.Init()
TowerService.Init()
Cmdr.Registry:RegisterDefaultCommands()
Cmdr.Registry:RegisterCommandsIn(ServerScriptService.server.core.commands)
