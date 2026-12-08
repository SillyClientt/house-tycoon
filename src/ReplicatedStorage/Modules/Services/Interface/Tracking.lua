--!strict
local Tracking = {}

--// Services
local GUS = game:GetService('GuiService')
local PLS = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local RPS = game:GetService('ReplicatedStorage')

local plrGui = (PLS.LocalPlayer :: Player).PlayerGui

local WINDOWS = {
	Store = 'StoreOpened',
	Career = 'CareerOpened',
	Daily = 'DailyOpened',
	Streets = 'StreetsOpened',
	Settings = 'SettingsOpened'
}

local HUD_PANELS = {
	Catalogue = 'ShopOpened',
	Jobs = 'JobsOpened'
}

local function watch(Object: GuiObject, Event: string)
	Object:GetPropertyChangedSignal('Visible'):Connect(function()
		if Object.Visible then
			RPS.Remotes.AnalyticsService.Track:FireServer(Event)
		end
	end)
end

local function device(): string
	if GUS:IsTenFootInterface() then
		return 'Console'
	elseif UIS.TouchEnabled and not UIS.KeyboardEnabled then
		return 'Touch'
	end

	return 'PC'
end

function Tracking:Init()
	RPS.Remotes.AnalyticsService.Track:FireServer('Device', device())

	for name, event in WINDOWS do
		task.spawn(function()
			local window = plrGui:WaitForChild(name):WaitForChild('Window') :: GuiObject
			watch(window, event)
		end)
	end

	local hud = plrGui:WaitForChild('HUD')

	for name, event in HUD_PANELS do
		task.spawn(function()
			watch(hud:WaitForChild(name) :: GuiObject, event)
		end)
	end
end

return Tracking
