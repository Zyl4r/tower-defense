local ServerScriptService = game:GetService("ServerScriptService")

local GamemodeService = require(ServerScriptService.server.features.gamemode.GamemodeService)

return function(__context: any): string
    GamemodeService.LoadGamemode("normal")
    GamemodeService.Init()

    return "Wave started successfully"
end
