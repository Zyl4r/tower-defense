local ServerScriptService = game:GetService("ServerScriptService")

local EnemyService = require(ServerScriptService.server.features.enemy.EnemyService)

return function(__context: any, id: string): string
    EnemyService.SpawnEnemy(id)
    return id .. " spawned successfully"
end
