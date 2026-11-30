--!strict
local Invasion = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local SDS = game:GetService('SoundService')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local IMG_CONFIGS = require(RPS.Modules.Configs.ImageConfigs)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local gui = (plrGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local invasion = gui:WaitForChild('Invasion')

-- update invasion status
local function updateStatus(Timer: number?)
	local timer = Timer or DAT_Client:get({'Invasion', 'Timer'})
	local active = DAT_Client:get({'Invasion', 'StoredInvasion', 'Active'})
	
	if timer <= 0 or active then
		invasion.Title.Text = 'INVASION!'
		invasion.Icon.Image = IMG_CONFIGS.Invasion.Active
	elseif timer <= 30 then
		invasion.Title.Text = 'Invasion imminent: '..math.ceil(timer)..'s'
		invasion.Icon.Image = IMG_CONFIGS.Invasion.Warning
	else
		invasion.Title.Text = 'Kingdom peaceful'
		invasion.Icon.Image = IMG_CONFIGS.Invasion.Peace
	end
end

-- initialize invasion interface
function Invasion:Init()
	local gold = DAT_Client:get('Gold')
	updateStatus()
	
	RPS.Remotes.InvasionService.UpdateTimer.OnClientEvent:Connect(updateStatus)
end

return Invasion
