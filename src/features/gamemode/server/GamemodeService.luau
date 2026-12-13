local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local EnemyTypes = require(ReplicatedStorage.shared.core.types.EnemyTypes)
local EconomyService = require(ServerScriptService.server.features.economy.EconomyService)
local EnemyService = require(ServerScriptService.server.features.enemy.EnemyService)
local TowerService = require(ServerScriptService.server.features.towers.TowerService)
local GamemodeTypes = require(ReplicatedStorage.shared.core.types.GamemodeTypes)
local WaveDefinitions = require(ServerScriptService.server.features.waves.WaveDefinitions)
local WaveService = require(ServerScriptService.server.features.waves.WaveService)

local currentGamemode
local baseHealth = 100

local GamemodeService = {}

function GamemodeService.LoadGamemode(gamemode): GamemodeTypes.Gamemode
	if not WaveDefinitions[gamemode] then
		warn(`[{script.Name}]: No gamemode "{gamemode}" found`)
	end

    baseHealth = 100
	currentGamemode = WaveDefinitions[gamemode]

	WaveService.LoadWaves(currentGamemode.Waves)
end

function GamemodeService.GetBaseHealth(): number
    return baseHealth
end

function GamemodeService.DamageBase(amount: number)
    baseHealth -= amount
    baseHealth = math.clamp(baseHealth, 0, 100)

    print("Enemy reached end! New health:", baseHealth)
end

function GamemodeService.Init()
    EnemyService.EnemyReached:Connect(function(enemy: EnemyTypes.Enemy)
        GamemodeService.DamageBase(enemy.Health)
    end)

	task.spawn(function()
		while true do
			if not currentGamemode then
				task.wait()
				continue
			end

			task.spawn(WaveService.NextWave)
			local currentWave, waveIndex = WaveService.GetCurrentWave()
			local waveDuration = if currentWave.WaveConfigs then currentWave.WaveConfigs.Duration else 40

			while waveDuration > 0 do
				print("time remaining: " .. waveDuration)

				for _ = 1, 10 do
					task.wait(0.1)

					if EnemyService.CountEnemies() <= 0 or baseHealth <= 0 then
						waveDuration = 0
						break
					end
				end

				if waveDuration == 0 then
					break
				end
				waveDuration -= 1
			end

			local intermission = currentGamemode.GamemodeConfigs.IntermissionDuration or 5

            task.delay(1, function()
                if baseHealth <= 0 then 
                    return
                end

                for _, player in Players:GetPlayers() do
                    local rewards = currentGamemode.GamemodeConfigs.WaveRewards(waveIndex)

                    print("Congrats on the wave, here is", rewards, "cash as a reward!")
                    EconomyService.AddCashToPlayer(player, rewards)
                end
            end)

			while intermission >= 1 and baseHealth > 0 do
				intermission -= 1
				print("Intermission: " .. intermission)

                if intermission == 0 or baseHealth <= 0 then
                    break
                end
                
                task.wait(1)
			end

			if table.find(currentGamemode.Waves, currentWave) == #currentGamemode.Waves or baseHealth <= 0 then
				print("Match ended!")
                task.spawn(EnemyService.ClearEnemies)
                task.spawn(TowerService.ClearTowers)
                currentGamemode = nil
			end
		end
	end)
end

return GamemodeService
