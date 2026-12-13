local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Signal = require(ReplicatedStorage.Packages.Signal)
local EconomyService = require(ServerScriptService.server.features.economy.EconomyService)
local PathUtils = require(ReplicatedStorage.shared.core.helpers.PathSpline)
local EnemyTypes = require(ReplicatedStorage.shared.core.types.EnemyTypes)
local EnemyDefinitions = require(ReplicatedStorage.shared.features.enemy.EnemyDefinitions)
local EnemyPackets = require(ReplicatedStorage.shared.features.enemy.EnemyPackets)

local mapPath = PathUtils.new(workspace.Map.Path.Waypoints)
const mapLength = mapPath:CalculateTotalLength()

local enemies = {}
local enemyCount = 0

local EnemyService = {}
EnemyService.EnemyReached = Signal()

function EnemyService.GetEnemies()
    return enemies
end

function EnemyService.CountEnemies()
    return enemyCount
end

function EnemyService.ClearEnemies()
    EnemyPackets.packets.clearEnemies.sendToAll()

    for _, enemy in enemies do
        enemies[enemy.UniqueId] = nil
        enemyCount -= 1
    end
end

function EnemyService.KillEnemy(uniqueId: string, reward: boolean?)
    local enemy = enemies[uniqueId]

    if not enemy then
        return
    end

    if reward == true or reward == nil then
        task.spawn(function()
            for _, player in Players:GetPlayers() do
                EconomyService.AddCashToPlayer(player, enemy.KillReward)
            end
        end)
    end

    EnemyPackets.packets.killEnemy.sendToAll(uniqueId)
    
    enemies[uniqueId] = nil
    enemyCount -= 1
end

function EnemyService.SpawnEnemy(id: string)
    local uniqueId = "enemy_" .. HttpService:GenerateGUID(false)
    local foundEnemy = EnemyDefinitions[id]

    if not foundEnemy then
        warn(`[{script.Name}]: No enemy found with id: ` .. id)
        return
    end
    
    local newEnemy: EnemyTypes.Enemy = {
        Name = foundEnemy.Name,
        Health = foundEnemy.MaxHealth,
        MaxHealth = foundEnemy.MaxHealth,
        WalkSpeed = foundEnemy.WalkSpeed,
        Id = id,
        UniqueId = uniqueId,
        KillReward = foundEnemy.KillReward,

        SpawnedAt = workspace:GetServerTimeNow(),
        DistanceTravelled = 0,
        Position = mapPath:GetPosition(0)
    }

    enemies[uniqueId] = newEnemy
    EnemyPackets.packets.spawnEnemy.sendToAll({
        Id = id,
        UniqueId = uniqueId,
        DistanceTravelled = newEnemy.DistanceTravelled,
        SpawnedAt = newEnemy.SpawnedAt,
        Position = newEnemy.Position
    })

    enemyCount += 1
end

function EnemyService.Init()
    RunService.PostSimulation:Connect(function(dt: number)
        for _, enemy: EnemyTypes.Enemy in enemies do
            local travelDistance = enemy.WalkSpeed * dt
            enemy.DistanceTravelled += travelDistance

            local alpha = math.clamp(enemy.DistanceTravelled / mapLength, 0, 1)

            if alpha >= 1 then
                EnemyService.EnemyReached:Fire(enemy)
                enemies[enemy.UniqueId] = nil
                enemyCount -= 1
                continue
            end

            enemy.Position = mapPath:GetPosition(alpha)
        end
    end)
end

return EnemyService
