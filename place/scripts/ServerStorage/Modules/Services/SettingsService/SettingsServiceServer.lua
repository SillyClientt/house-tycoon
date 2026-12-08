--!strict
local SettingsServiceServer = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

--// Modules
local DAT_Server = require(RPS.Modules.Packages.DataService).server
local SET_CONFIGS = require(RPS.Modules.Configs.SettingsConfigs)

local lastSave: {[Player]: number} = {}
local numbers: {[string]: boolean} = {Master = true}
local switches: {[string]: boolean} = {}

for _, config in SET_CONFIGS.Groups do
	numbers[config.Id] = true
end

for _, config in SET_CONFIGS.Toggles do
	switches[config.Id] = true
end

function SettingsServiceServer:Init()
	RPS.Remotes.SettingsService.Save.OnServerEvent:Connect(function(Player, Values: any)
		if typeof(Values) ~= 'table' or os.clock() - (lastSave[Player] or 0) < 1 or not DAT_Server:hasProfile(Player) then
			return
		end

		lastSave[Player] = os.clock()

		local clean = {}

		for key, value in Values do
			if numbers[key] and typeof(value) == 'number' and value == value then
				clean[key] = math.round(math.clamp(value, 0, 1) * 20) / 20
			elseif switches[key] and typeof(value) == 'boolean' then
				clean[key] = value
			end
		end

		DAT_Server:set(Player, 'Settings', clean, true)
	end)

	PLS.PlayerRemoving:Connect(function(Player)
		lastSave[Player] = nil
	end)
end

return SettingsServiceServer
