local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EnemyDefinitions = require(ReplicatedStorage.shared.features.enemy.EnemyDefinitions)
local EnemyPackets = require(ReplicatedStorage.shared.features.enemy.EnemyPackets)
local EnemyTypes = require(ReplicatedStorage.shared.core.types.EnemyTypes)
local PathUtils = require(ReplicatedStorage.shared.core.helpers.PathSpline)

local waypointsFolder = workspace.Map.Path:WaitForChild("Waypoints")

local enemies = {}

local EnemyController = {}

function EnemyController.GetEnemies()
	return enemies
end

function EnemyController.RenderEnemy(enemyData: EnemyTypes.EnemyProperties)
	local id = enemyData.UniqueId

	if not id then
		return
	end

	local foundEnemy = EnemyDefinitions[enemyData.Id]

	if not foundEnemy then
		return
	end

	local newEnemyRender = Instance.new("Part")
	newEnemyRender.Name = enemyData.UniqueId
	newEnemyRender.Anchored = true
	newEnemyRender.Size = Vector3.one
	newEnemyRender.Parent = workspace.RenderedEnemies

	if enemyData.Id == "tank" then
		newEnemyRender.Color = Color3.fromRGB(77, 76, 76)
	elseif enemyData.Id == "fast" then
		newEnemyRender.Color = Color3.fromRGB(112, 210, 240)
	else
		newEnemyRender.Color = Color3.fromRGB(50, 124, 56)
	end

	local newEnemy = {}
	newEnemy.Health = foundEnemy.Health
	newEnemy.Name = foundEnemy.Name
	newEnemy.MaxHealth = foundEnemy.MaxHealth
	newEnemy.WalkSpeed = foundEnemy.WalkSpeed
	newEnemy.SpawnedAt = enemyData.SpawnedAt
	newEnemy.DistanceTravelled = enemyData.DistanceTravelled
	newEnemy.Position = enemyData.Position
	newEnemy.Id = enemyData.Id
	newEnemy.UniqueId = enemyData.UniqueId
	newEnemy.RenderedModel = newEnemyRender

	local rng = Random.new()
	newEnemy.SideOffset = rng:NextNumber(-0.5, 0.5)

	enemies[id] = newEnemy
end

function EnemyController.DestroyEnemy(uniqueId: string)
	local enemy = enemies[uniqueId]

	if enemy and enemy.RenderedModel then
		enemy.RenderedModel:Destroy()
	end

	enemies[uniqueId] = nil
end

function EnemyController.ClearEnemies()
	for _, enemy in enemies do
		EnemyController.DestroyEnemy(enemy.UniqueId)
	end
end

function EnemyController.Init()
	local mapPath = PathUtils.new(waypointsFolder)
	local mapLength = mapPath:CalculateTotalLength()

	EnemyPackets.packets.spawnEnemy.listen(EnemyController.RenderEnemy)
	EnemyPackets.packets.clearEnemies.listen(EnemyController.ClearEnemies)
	EnemyPackets.packets.killEnemy.listen(function(id: string)
		local enemy = enemies[id]

		if not enemy then
			return
		end

		task.delay(0.05, EnemyController.DestroyEnemy, id)
	end)

	local parts = table.create(1000)
	local cframes = table.create(1000)

	RunService.PreRender:Connect(function(dt: number)
		table.clear(parts)
		table.clear(cframes)

		for _, enemy in enemies do
			local renderedEnemy = enemy.RenderedModel

			if not renderedEnemy then
				continue
			end

			enemy.DistanceTravelled += enemy.WalkSpeed * dt

			local alpha = math.clamp(enemy.DistanceTravelled / mapLength, 0, 1)

			if alpha >= 1 then
				if enemy.RenderedModel then
					enemy.RenderedModel:Destroy()
				end

				enemies[enemy.UniqueId] = nil
				continue
			end

			local currentPos = mapPath:GetFastPosition(alpha)
			local lookAheadPos = mapPath:GetFastPosition(alpha + 0.001)

			local targetCFrame = CFrame.lookAt(currentPos, lookAheadPos)
			local offsetPosition = currentPos + (targetCFrame.RightVector * enemy.SideOffset)

			local currentCFrame = renderedEnemy.CFrame
			local smoothRotation = currentCFrame.Rotation:Lerp(targetCFrame.Rotation, math.clamp(15 * dt, 0, 1))

			table.insert(parts, renderedEnemy)
			table.insert(cframes, CFrame.new(offsetPosition) * smoothRotation)

			enemy.Position = currentPos
		end

        workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

return EnemyController
