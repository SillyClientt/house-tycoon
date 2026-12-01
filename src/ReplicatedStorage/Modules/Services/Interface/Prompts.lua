--!strict
-- Roblox prompts at happy moments, right after a house is sold:
--   1st and 3rd house: favorite the game
--   2nd house (or the first rented house): turn on notifications for this game
--   4th house: invite friends
-- At most one prompt per house, and only when no window or tutorial is in the way.
local Prompts = {}

local AES = game:GetService('AvatarEditorService')
local ENS = game:GetService('ExperienceNotificationService')
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

local plr = PLS.LocalPlayer :: Player
local plrGui = plr:WaitForChild('PlayerGui')

local TUT_CONFIGS = require(RPS.Modules.Configs.TutorialConfigs)

local WAIT_AFTER_SALE = 4
local GIVE_UP_AFTER = 90
local BUSY_WINDOWS = {'HouseDone', 'Daily', 'Store', 'Career', 'Streets', 'Settings'}

local askedNotify = false
local running = false

local function isBusy(): boolean
	local step = plr:GetAttribute('TutorialStep')

	if typeof(step) == 'number' and step ~= TUT_CONFIGS.Done then
		return true
	end

	for _, name in BUSY_WINDOWS do
		local gui = plrGui:FindFirstChild(name)
		local window = gui and gui:FindFirstChild('Window') :: GuiObject?

		if window and window.Visible then
			return true
		end
	end

	return false
end

local function favorite()
	RPS.Remotes.AnalyticsService.Track:FireServer('FavoritePrompted')
	pcall(AES.PromptSetFavorite, AES, game.PlaceId, Enum.AvatarItemType.Asset, true)
end

local function notifications()
	if askedNotify then
		return
	end

	askedNotify = true

	local ok, can = pcall(ENS.CanPromptOptInAsync, ENS)

	if ok and can then
		RPS.Remotes.AnalyticsService.Track:FireServer('NotifyPrompted')
		pcall(ENS.PromptOptIn, ENS)
	end
end

local function invite()
	local INV = require(script.Parent.Invite) :: any
	INV:Prompt()
end

-- waits for a calm moment, then shows the prompt
local function later(Prompt: () -> ())
	if running then
		return
	end

	running = true

	task.spawn(function()
		task.wait(WAIT_AFTER_SALE)
		local started = os.clock()

		while isBusy() and os.clock() - started < GIVE_UP_AFTER do
			task.wait(1)
		end

		if not isBusy() then
			Prompt()
		end

		running = false
	end)
end

local ON_HOUSE: {[number]: () -> ()} = {
	[1] = favorite,
	[2] = notifications,
	[3] = favorite,
	[4] = invite
}

function Prompts:Init()
	task.spawn(function()
		local houses = plr:WaitForChild('leaderstats'):WaitForChild('Houses') :: IntValue
		local last = houses.Value

		houses.Changed:Connect(function(Value)
			local prompt = if Value > last then ON_HOUSE[Value] else nil
			last = Value

			if prompt then
				later(prompt)
			end
		end)
	end)

	-- the first time a house gets rented in this visit is also a good moment for notifications
	task.spawn(function()
		local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient) :: any
		local before = -1

		while not askedNotify do
			task.wait(2)

			local rented = 0

			for _, lot in PLT_Client:GetLots() do
				if lot:GetAttribute('State') == 'Rented' then
					rented += 1
				end
			end

			if before >= 0 and rented > before then
				later(notifications)
			end

			before = rented
		end
	end)
end

return Prompts
