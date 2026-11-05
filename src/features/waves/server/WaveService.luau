local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local EnemyService = require(ServerScriptService.server.features.enemy.EnemyService)
local GamemodeTypes = require(ReplicatedStorage.shared.core.types.GamemodeTypes)
local WaveDefinitions = require(script.Parent.WaveDefinitions)

local currentWave = 0
local loadedGamemode: GamemodeTypes.Gamemode = nil

local WaveService = {}

function WaveService.LoadGamemode(gamemode)
    if not WaveDefinitions[gamemode] then
        warn(`[{script.Name}]: No gamemode "{gamemode}" found`)
    end

    loadedGamemode = WaveDefinitions[gamemode]
end

function WaveService.StartWave()
    currentWave += 1

    if not loadedGamemode then
        WaveService.LoadGamemode("normal")
    end

    local foundWave = loadedGamemode.Waves[currentWave]
    
    for _, enemies in foundWave.Enemies do 
        for _ = 1, enemies.Amount do
            EnemyService.SpawnEnemy(enemies.EnemyId)
            task.wait(enemies.Interval)
        end
    end
end

return WaveService
