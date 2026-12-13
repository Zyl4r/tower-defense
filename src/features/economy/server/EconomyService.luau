local Players = game:GetService("Players")

local trackedPlayers = {}

local EconomyService = {}

function EconomyService.OnPlayerAdded(player: Player)
    trackedPlayers[player] = 500
end

function EconomyService.OnPlayerRemoving(player: Player)
    trackedPlayers[player] = nil
end
function EconomyService.GetPlayerCash(player: Player): number
    return trackedPlayers[player]
end

function EconomyService.TryCashSpend(player: Player, spendAmount: number): boolean
    local playerCash = trackedPlayers[player]

    if playerCash < spendAmount then
        return false
    end

    EconomyService.RemoveCashFromPlayer(player, spendAmount)

    return true
end

function EconomyService.AddCashToPlayer(player: Player, amount: number)
    local playerCash = trackedPlayers[player]

    trackedPlayers[player] = playerCash + amount
    print("New player cash:", trackedPlayers[player])
end

function EconomyService.RemoveCashFromPlayer(player: Player, amount: number)
    local playerCash = trackedPlayers[player]

    trackedPlayers[player] = playerCash - amount

    print("New player cash:", trackedPlayers[player])
end

function EconomyService.UpdatePlayerCash(player: Player, callback: (current: number) -> number)
    local playerCash = trackedPlayers[player]
    local newValue = callback(playerCash)

    trackedPlayers[player] = newValue
end

function EconomyService.Init()
    for _, player in Players:GetPlayers() do
        task.spawn(EconomyService.OnPlayerAdded, player)
    end

    Players.PlayerAdded:Connect(EconomyService.OnPlayerAdded)
    Players.PlayerRemoving:Connect(EconomyService.OnPlayerRemoving)
end

return EconomyService
