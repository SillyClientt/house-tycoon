--!strict
local RPS = game:GetService('ReplicatedStorage')

local DAT_Client = require(RPS.Modules.Packages.DataService).client

task.spawn(function()
	DAT_Client:init()
end)

local function safeRequire(Module: ModuleScript)
	local success, result = pcall(function()
		(require(Module) :: {Init: (self: any) -> ()}):Init()
	end)

	if not success then
		warn(`Failed to require {Module.Name}: {result}`)
	end
end

safeRequire(RPS.Modules.Services.SettingsService.SettingsServiceClient)
safeRequire(RPS.Modules.Services.PlotService.PlotServiceClient)
safeRequire(RPS.Modules.Services.BuildService.BuildServiceClient)
safeRequire(RPS.Modules.Services.FurnitureService.FurnitureServiceClient)
safeRequire(RPS.Modules.Services.ViewService.ViewServiceClient)
safeRequire(RPS.Modules.Services.EventService.EventServiceClient)
safeRequire(RPS.Modules.Services.ProfessionService.ProfessionServiceClient)
safeRequire(RPS.Modules.Services.StoreService.StoreServiceClient)
safeRequire(RPS.Modules.Services.DailyService.DailyServiceClient)
safeRequire(RPS.Modules.Services.SocialService.SocialServiceClient)
safeRequire(RPS.Modules.Services.AmbienceService.AmbienceServiceClient)
safeRequire(RPS.Modules.Services.AnimalService.AnimalServiceClient)
safeRequire(RPS.Modules.Services.CameraService.CameraServiceClient)
safeRequire(RPS.Modules.Services.PromptsService.PromptsServiceClient)
safeRequire(RPS.Modules.Services.BoardService.BoardServiceClient)
safeRequire(RPS.Modules.Services.Interface)
