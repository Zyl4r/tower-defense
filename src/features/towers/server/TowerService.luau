local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local EconomyService = require(ServerScriptService.server.features.economy.EconomyService)
local EnemyTypes = require(ReplicatedStorage.shared.core.types.EnemyTypes)
local EnemyService = require(ServerScriptService.server.features.enemy.EnemyService)
local TowerPackets = require(ReplicatedStorage.shared.features.towers.TowerPackets)

export type Tower = {
	Name: string,
	Id: string,
	Damage: number,
	Rate: number,
	Range: number,
	Position: Vector3,
    OccupyingRadius: number,
	TargetMode: "First" | "Last" | "Strongest" | "Weakest",
	LastDamage: number,
    Cost: number,
    UniqueId: string,
    Owner: Player,
}

local towers: { Tower } = {}

local TowerService = {}

local function getTarget(enemies, tower: Tower): (EnemyTypes.Enemy?, string?)
	local towerPos = tower.Position
	local rangeSquared = tower.Range ^ 2

	local bestEnemy = nil
	local bestMetric = -1
    local index = nil

	for id, enemy in enemies do
		if not enemy.Position then
			continue
		end

		-- Fast squared-distance calculation
		local offset = enemy.Position - towerPos
		local distanceSquared = (offset.X * offset.X) + (offset.Y * offset.Y) + (offset.Z * offset.Z)
		local targetingMode = tower.TargetMode

		-- Is the enemy within the tower's circle?
		if distanceSquared <= rangeSquared then
			if targetingMode == "First" then
				-- "First" means the highest DistanceTravelled
				if enemy.DistanceTravelled > bestMetric then
					bestMetric = enemy.DistanceTravelled
					bestEnemy = enemy
                    index = id
				end
			elseif targetingMode == "Last" then
				-- "Last" means the lowest DistanceTravelled
				if bestMetric == -1 or enemy.DistanceTravelled < bestMetric then
					bestMetric = enemy.DistanceTravelled
					bestEnemy = enemy
                    index = id
				end
			elseif targetingMode == "Strongest" then
				-- "Strongest" looks at enemy health
				if enemy.Health > bestMetric then
					bestMetric = enemy.Health
					bestEnemy = enemy
                    index = id
				end
			end
		end
	end

	return bestEnemy, index -- Returns the enemy data object (or nil if none in range)
end

function TowerService.DestroyTower(uniqueId: string)
    if not towers[uniqueId] then
        return
    end

    towers[uniqueId] = nil
end

function TowerService.SpawnTower(towerId: string, cf: CFrame, player: Player)
    local uniqueId = "enemy_" .. HttpService:GenerateGUID(false)
	local newTower: Tower = {
		Name = "Test",
		Id = towerId,
		Damage = 2,
		Rate = 1,
		Range = 6,
		Position = cf.Position,
		TargetMode = "First",
        OccupyingRadius = 1.5,
		LastDamage = os.clock(),
        Cost = 100,
        Owner = player,
        UniqueId = uniqueId
	}

    local success = EconomyService.TryCashSpend(player, newTower.Cost)

    if not success then
        return
    end

	towers[uniqueId] = newTower

	TowerPackets.packets.spawnTower.sendToAll({
		towerId = towerId,
		cf = cf,
        spawnTime = newTower.LastDamage,
        uniqueId = uniqueId
	})
end

function TowerService.ClearTowers()
    TowerPackets.packets.clearTowers.sendToAll()

    for _, tower in towers do
        towers[tower.UniqueId] = nil
    end
end

function TowerService.Init()
	RunService.PostSimulation:Connect(function(_: number)
		local enemies = EnemyService.GetEnemies()

		for _, tower in towers do
			if os.clock() - tower.LastDamage < tower.Rate then
				continue
			end

			local target, uniqueId = getTarget(enemies, tower)

			if not target then
				continue
			end

            target.Health -= tower.Damage

            if target.Health <= 0 then
                EnemyService.KillEnemy(uniqueId)
            end

			tower.LastDamage = os.clock()
		end
	end)
end

return TowerService
