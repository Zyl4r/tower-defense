local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ByteNet = require(ReplicatedStorage.Packages.ByteNet)

return ByteNet.defineNamespace("towerPackets", function()
    return {
        packets = {
            spawnTower = ByteNet.definePacket({
                value = ByteNet.struct({
                    towerId = ByteNet.string,
                    cf = ByteNet.cframe,
                    spawnTime = ByteNet.uint16,
                    uniqueId = ByteNet.string
                })
            }),

            clearTowers = ByteNet.definePacket({
                value = ByteNet.nothing
            })
        }
    }
end)