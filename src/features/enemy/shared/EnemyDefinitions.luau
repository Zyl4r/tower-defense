local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyTypes = require(ReplicatedStorage.shared.core.types.EnemyTypes)

return {
    ["normal"] = {
        Name = "Normal",
        Health = 12,
        MaxHealth = 12,
        WalkSpeed = 3,
        KillReward = 5
    },
    ["fast"] = {
        Name = "Fast",
        Health = 6,
        MaxHealth = 6,
        WalkSpeed = 5.5,
        KillReward = 5
    },
    ["tank"] = {
        Name = "Tank",
        Health = 18,
        MaxHealth = 18,
        WalkSpeed = 2.5,
        KillReward = 5
    },
} :: { [string]: EnemyTypes.EnemyProperties }