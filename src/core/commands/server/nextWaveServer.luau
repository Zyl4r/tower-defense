local ServerScriptService = game:GetService("ServerScriptService")

local WaveService = require(ServerScriptService.server.features.waves.WaveService)

return function(__context: any): string
    WaveService.StartWave()

    return "Wave started successfully"
end
