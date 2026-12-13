local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GamemodeTypes = require(ReplicatedStorage.shared.core.types.GamemodeTypes)
return {
	["normal"] = {
        GamemodeConfigs = {
            WaveRewards = function(wavesCompleted: number)
                return (200 + (wavesCompleted - 1) * 150) * (1 - 0.1 * #Players:GetPlayers())
            end,
            IntermissionDuration = 5,
        },
		Waves = {
			[1] = {
				Enemies = {
					{ EnemyId = "normal", Amount = 4, Interval = 0.5 },
				},
			},
			[2] = {
				Enemies = {
					{ EnemyId = "normal", Amount = 6, Interval = 0.5 },
				},
			},
			[3] = {
				Enemies = {
					{ EnemyId = "normal", Amount = 6, Interval = 0.5 },
					{ EnemyId = "fast", Amount = 3, Interval = 0.5 },
				},
			},
			[4] = {
				Enemies = {
					{ EnemyId = "fast", Amount = 6, Interval = 0.5 },
					{ EnemyId = "normal", Amount = 8, Interval = 0.5 },
				},
			},
			[5] = {
				Enemies = {
					{ EnemyId = "normal", Amount = 8, Interval = 0.5 },
					{ EnemyId = "fast", Amount = 6, Interval = 0.5 },
					{ EnemyId = "tank", Amount = 4, Interval = 0.5 },
				},
			},
		},
	},
} :: { [string]: GamemodeTypes.Gamemode }
