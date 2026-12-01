--!strict
local TutorialServiceServer = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local ANL_SSignals = require(SSG.Modules.Services.AnalyticsService.AnalyticsServerSignals)
local PLT_SSignals = require(SSG.Modules.Services.PlotService.PlotServerSignals)
local PLT_Server = require(SSG.Modules.Services.PlotService.PlotServiceServer)
local HSE_Server = require(SSG.Modules.Services.HouseService.HouseServiceServer)
local TUT_CONFIGS = require(RPS.Modules.Configs.TutorialConfigs)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)

local DONE = TUT_CONFIGS.Done

local queued: {[Player]: boolean} = {}

local function getLots(Player: Player): {Instance}
	local plot = PLT_Server:GetPlot(Player)
	local list = {}

	if not plot then
		return list
	end

	for _, lot in (plot:FindFirstChild('Lots') :: Folder):GetChildren() do
		if lot:GetAttribute('Unlocked') == true then
			table.insert(list, lot)
		end
	end

	return list
end

local function hasItem(Player: Player, Folder: string, Check: ((Instance) -> boolean)?): boolean
	for _, lot in getLots(Player) do
		for _, story in BLD_UTILS.GetStories(lot) do
			for _, item in BLD_UTILS.GetFolder(story, Folder):GetChildren() do
				if not Check or Check(item) then
					return true
				end
			end
		end
	end

	return false
end

local function isWindow(Item: Instance): boolean
	local config = BLD_CONFIGS.Openings[Item:GetAttribute('Id') :: any]

	return Item:GetAttribute('Category') == 'Openings' and config ~= nil and config.Kind == 'Window'
end

local function hasRoom(Player: Player): boolean
	for _, lot in getLots(Player) do
		local walls = BLD_UTILS.GetFolder(lot, 'Walls'):GetChildren()

		if #walls < 4 then
			continue
		end

		local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge

		for _, wall in walls do
			local _, x, z = GRD_UTILS.ParseEdgeKey(wall.Name)

			minX, maxX = math.min(minX, x), math.max(maxX, x)
			minZ, maxZ = math.min(minZ, z), math.max(maxZ, z)
		end

		for x = minX, maxX do
			for z = minZ, maxZ do
				if BLD_UTILS.FindRoom(lot, x, z) then
					return true
				end
			end
		end
	end

	return false
end

local CHECKS: {[string]: (Player) -> boolean} = {
	Claim = function(Player)
		return PLT_Server:GetPlot(Player) ~= nil
	end,
	Client = function(Player)
		for _, lot in getLots(Player) do
			if lot:GetAttribute('JobType') then
				return true
			end
		end

		return false
	end,
	Walls = hasRoom,
	Floor = function(Player)
		return hasItem(Player, 'Floors')
	end,
	Door = function(Player)
		return hasItem(Player, 'Walls', function(Item)
			return Item:GetAttribute('Category') == 'Openings' and not isWindow(Item)
		end)
	end,
	Window = function(Player)
		return hasItem(Player, 'Walls', isWindow)
	end,
	Roof = function(Player)
		return hasItem(Player, 'Roofs')
	end,
	Furnish = function(Player)
		return hasItem(Player, 'Furniture')
	end,
	Sell = function(Player)
		return (DAT_Server:get(Player, 'Houses') or 0) > 0
	end
}

local function setStep(Player: Player, Step: number)
	Player:SetAttribute('TutorialStep', Step)
	DAT_Server:set(Player, 'Tutorial', Step, true)
end

local function finish(Player: Player, Rewarded: boolean)
	setStep(Player, DONE)

	if Rewarded then
		ECN_SSignals.Reward:Fire(Player, {Dirhams = TUT_CONFIGS.Reward, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Onboarding}, 'Tutorial')
		ANL_SSignals.Track:Fire(Player, 'TutorialDone')
		RPS.Remotes.InterfaceService.Celebrate:FireClient(Player, 'YOU DID IT!', 'YOU ARE A REAL BUILDER NOW! +'..TUT_CONFIGS.Reward..' DIRHAMS')
	else
		ANL_SSignals.Track:Fire(Player, 'TutorialSkipped')
	end
end

local function evaluate(Player: Player)
	local step = Player:GetAttribute('TutorialStep')

	if typeof(step) ~= 'number' or step == DONE or not DAT_Server:hasProfile(Player) then
		return
	end

	local current = step

	while current <= #TUT_CONFIGS.Steps do
		local check = CHECKS[TUT_CONFIGS.Steps[current].Id]

		if not check or not check(Player) then
			break
		end

		current += 1
	end

	-- a small reward for every step finished, so the first house pays off before the end
	for done = step, current - 1 do
		local reward = TUT_CONFIGS.StepRewards[TUT_CONFIGS.Steps[done].Id]

		if reward then
			ECN_SSignals.Reward:Fire(Player, {Dirhams = reward, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Onboarding}, 'TutorialStep')
			RPS.Remotes.InterfaceService.Notify:FireClient(Player, 'NICE! +'..reward..' DIRHAMS', Color3.fromRGB(80, 200, 110), 'ClaimReward')
		end
	end

	if current > #TUT_CONFIGS.Steps then
		finish(Player, true)
	elseif current ~= step then
		setStep(Player, current)
	end

	-- the first house starts by itself: no walking to the board and reading it on the first visit
	if current <= #TUT_CONFIGS.Steps and TUT_CONFIGS.Steps[current].Id == 'Client' then
		local first = getLots(Player)[1]

		if first and not first:GetAttribute('JobType') then
			HSE_Server:Accept(Player, first, 0)
			task.defer(evaluate, Player)
		end
	end
end

local function queue(Player: Player)
	if queued[Player] then
		return
	end

	queued[Player] = true

	task.delay(0.3, function()
		queued[Player] = nil

		if Player.Parent == PLS then
			evaluate(Player)
		end
	end)
end

local function load(Player: Player)
	DAT_Server:waitForData(Player)

	if Player.Parent ~= PLS then
		return
	end

	local saved = DAT_Server:get(Player, 'Tutorial')
	local houses = DAT_Server:get(Player, 'Houses') or 0

	if saved == DONE or houses > 0 then
		Player:SetAttribute('TutorialStep', DONE)

		if saved ~= DONE then
			DAT_Server:set(Player, 'Tutorial', DONE, true)
		end

		return
	end

	local step = if typeof(saved) == 'number' and saved >= 1 then saved else 1

	if step == 1 then
		ANL_SSignals.Track:Fire(Player, 'TutorialStarted')
		task.spawn(PLT_Server.ClaimFirst, PLT_Server, Player)
	end

	setStep(Player, step)
	queue(Player)
end

function TutorialServiceServer:Init()
	ANL_SSignals.Track:Connect(function(Player)
		queue(Player)
	end)

	PLT_SSignals.Claimed:Connect(function(Player)
		queue(Player)
	end)

	RPS.Remotes.TutorialService.Skip.OnServerEvent:Connect(function(Player)
		local step = Player:GetAttribute('TutorialStep')

		if typeof(step) == 'number' and step ~= DONE and step >= TUT_CONFIGS.SkipFrom then
			finish(Player, false)
		end
	end)

	PLS.PlayerAdded:Connect(load)
	PLS.PlayerRemoving:Connect(function(Player)
		queued[Player] = nil
	end)

	for _, player in PLS:GetPlayers() do
		task.spawn(load, player)
	end

	task.spawn(function()
		while true do
			task.wait(3)

			for _, player in PLS:GetPlayers() do
				evaluate(player)
			end
		end
	end)
end

return TutorialServiceServer
