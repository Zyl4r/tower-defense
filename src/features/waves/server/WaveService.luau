local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local EnemyService = require(ServerScriptService.server.features.enemy.EnemyService)
local GamemodeTypes = require(ReplicatedStorage.shared.core.types.GamemodeTypes)

local currentWave = 0
local loadedWaves: { GamemodeTypes.Wave } = nil

local WaveService = {}

function WaveService.LoadWaves(waves: { GamemodeTypes.Wave })
    loadedWaves = waves
    currentWave = 0
end

function WaveService.GetCurrentWave(): (GamemodeTypes.Wave, number)
    return loadedWaves[currentWave], currentWave
end

function WaveService.NextWave()
    currentWave += 1

    local foundWave = loadedWaves[currentWave]

    if not foundWave then
        return
    end
    
    for _, enemies in foundWave.Enemies do 
        for _ = 1, enemies.Amount do
            EnemyService.SpawnEnemy(enemies.EnemyId)
            task.wait(enemies.Interval)
        end
    end
end

return WaveService
