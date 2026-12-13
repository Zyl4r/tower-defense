local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ByteNet = require(ReplicatedStorage.Packages.ByteNet)

return ByteNet.defineNamespace("enemyPackets", function()
	return {
		packets = {
			spawnEnemy = ByteNet.definePacket({
				value = ByteNet.struct({
					Id = ByteNet.string,
                    UniqueId = ByteNet.string,
					SpawnedAt = ByteNet.uint16,
					DistanceTravelled = ByteNet.uint16,
                    Position = ByteNet.vec3
				}),
			}),

            killEnemy = ByteNet.definePacket({
                value = ByteNet.string
            }),

            clearEnemies = ByteNet.definePacket({
                value = ByteNet.nothing
            })
		},
	}
end)
