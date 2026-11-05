local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EnemyPackets = require(ReplicatedStorage.shared.features.enemy.EnemyPackets)
local PathUtils = require(ReplicatedStorage.shared.core.helpers.PathSpline)
local EnemyDefinitions = require(ReplicatedStorage.shared.features.enemy.EnemyDefinitions)

local waypointsFolder = workspace.Map.Path:WaitForChild("Waypoints")

-- FIXED: Change this to a dictionary structure keyed by unique enemy IDs
local enemies = {}

local EnemyController = {}

function EnemyController.GetEnemies()
	return enemies
end

function EnemyController.Init()
	local mapPath = PathUtils.new(waypointsFolder)
	local mapLength = mapPath:CalculateTotalLength()

	EnemyPackets.packets.spawnEnemy.listen(function(data)
		local id = data.UniqueId

		if not id then
			return
		end

        local foundEnemy = EnemyDefinitions[data.Id]

        if not foundEnemy then
            return
        end

		local newEnemyRender = Instance.new("Part")
		newEnemyRender.Name = data.UniqueId
		newEnemyRender.Anchored = true
		newEnemyRender.Size = Vector3.one
		newEnemyRender.Parent = workspace.RenderedEnemies

        if data.Id == "tank" then
            newEnemyRender.Color = Color3.fromRGB(77, 76, 76)
        elseif data.Id == "fast" then
            newEnemyRender.Color = Color3.fromRGB(112, 210, 240)
        else
            newEnemyRender.Color = Color3.fromRGB(50, 124, 56)
        end

        local newEnemy = {}

        newEnemy.Health = foundEnemy.Health
        newEnemy.Name = foundEnemy.Name
        newEnemy.MaxHealth = foundEnemy.MaxHealth
        newEnemy.WalkSpeed = foundEnemy.WalkSpeed
        newEnemy.SpawnedAt = data.SpawnedAt
        newEnemy.DistanceTravelled = data.DistanceTravelled
        newEnemy.Position = data.Position
        newEnemy.Id = data.Id
        newEnemy.UniqueId = data.UniqueId
		newEnemy.RenderedModel = newEnemyRender
		local rng = Random.new()
		newEnemy.SideOffset = rng:NextNumber(-0.5, 0.5)

		enemies[id] = newEnemy

        print(id)
	end)

	EnemyPackets.packets.killEnemy.listen(function(id: string)
		local enemy = enemies[id]

		if not enemy then
			return
		end

		task.delay(0.05, function()
			if enemy and enemy.RenderedModel then
				enemy.RenderedModel:Destroy()
			end

			enemies[id] = nil
		end)
	end)

	RunService.PreRender:Connect(function(dt: number)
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

			local currentPos = mapPath:GetPosition(alpha)
			local lookAheadPos = mapPath:GetPosition(alpha + 0.001)

			local targetCFrame = CFrame.lookAt(currentPos, lookAheadPos)
			local offsetPosition = currentPos + (targetCFrame.RightVector * enemy.SideOffset)

			local currentCFrame = renderedEnemy.CFrame
			local smoothRotation = currentCFrame.Rotation:Lerp(targetCFrame.Rotation, math.clamp(15 * dt, 0, 1))

			renderedEnemy.CFrame = CFrame.new(offsetPosition) * smoothRotation
			enemy.Position = currentPos
		end
	end)
end

return EnemyController
