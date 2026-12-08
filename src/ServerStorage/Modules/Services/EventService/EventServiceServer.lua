--!strict
local EventServiceServer = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local WKS = game:GetService('Workspace')

--// Modules
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local HSE_SSignals = require(SSG.Modules.Services.HouseService.HouseServerSignals)
local HSE_Server = require(SSG.Modules.Services.HouseService.HouseServiceServer)
local EVT_CONFIGS = require(RPS.Modules.Configs.EventConfigs)
local STL_CONFIGS = require(RPS.Modules.Configs.StyleConfigs)
local JOB_CONFIGS = require(RPS.Modules.Configs.JobConfigs)
local JOB_UTILS = require(RPS.Modules.Utils.JobUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local PRO_UTILS = require(RPS.Modules.Utils.ProfessionUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local random = Random.new()
local likes: {[Instance]: {[Player]: boolean}} = {}
local prompts: {ProximityPrompt} = {}
local challengeIndex = 0

local function notify(Player: Player, Message: string, Color: Color3?)
	RPS.Remotes.InterfaceService.Notify:FireClient(Player, Message, Color or Color3.fromRGB(255, 220, 90))
end

local function reward(Player: Player, Amount: number, Tag: string)
	ECN_SSignals.Reward:Fire(Player, {Dirhams = Amount, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, Tag)
end

local function celebrateAll(Title: string, Text: string)
	RPS.Remotes.InterfaceService.Celebrate:FireAllClients(Title, Text)
end

local function getLots(): {Instance}
	local lots = {}

	for _, plot in WKS.Plots:GetChildren() do
		local folder = plot:FindFirstChild('Lots')

		if folder and typeof(plot:GetAttribute('Owner')) == 'number' then
			for _, lot in folder:GetChildren() do
				table.insert(lots, lot)
			end
		end
	end

	return lots
end

local function countFloors(Lot: Instance): number
	local count = 0

	for _, story in BLD_UTILS.GetStories(Lot) do
		count += #BLD_UTILS.GetFolder(story, 'Floors'):GetChildren()
	end

	return count
end

local function getBoardPart(Lot: Instance): BasePart?
	local board = Lot:FindFirstChild('Board')

	if not board then
		return nil
	end

	return if board:IsA('BasePart') then board else board:FindFirstChildWhichIsA('BasePart', true)
end

local function updateSeasons()
	local now = os.date('!*t') :: {[string]: number}
	local today = now.year * 10000 + now.month * 100 + now.day
	local active = {}

	for _, season in EVT_CONFIGS.Seasons do
		if season.Dates then
			for _, range in season.Dates do
				if today >= range[1] * 10000 + range[2] * 100 + range[3] and today <= range[4] * 10000 + range[5] * 100 + range[6] then
					table.insert(active, season.Id)
				end
			end
		elseif table.find(season.Months, now.month) then
			table.insert(active, season.Id)
		end
	end

	RPS:SetAttribute('Seasons', table.concat(active, ','))
end

local function nextChallenge()
	challengeIndex = challengeIndex % #EVT_CONFIGS.Challenges + 1

	RPS:SetAttribute('Challenge', EVT_CONFIGS.Challenges[challengeIndex].Id)
	RPS:SetAttribute('ChallengeCount', 0)
end

local function matchesChallenge(Id: string, Info: {[string]: any}): boolean
	local rooms = Info.Rooms or {}

	if Id == 'Stars' then
		return (Info.Stars or 0) >= 4
	elseif Id == 'Gym' then
		return (rooms.Gym or 0) > 0
	elseif Id == 'Playroom' then
		return (rooms.Playroom or 0) > 0
	elseif Id == 'Floors' then
		return (Info.Stories or 1) >= 2
	elseif Id == 'Fixer' then
		return Info.Type == 'Renovation'
	elseif Id == 'Free' then
		return Info.Type == 'Free'
	end

	return false
end

local function progressChallenge(Player: Player, Info: {[string]: any})
	local config = EVT_CONFIGS.Challenges[challengeIndex]

	if not config or not matchesChallenge(config.Id, Info) then
		return
	end

	local count = (RPS:GetAttribute('ChallengeCount') or 0) + 1

	RPS:SetAttribute('ChallengeCount', count)
	notify(Player, 'SERVER CHALLENGE '..count..'/'..config.Goal..'!')

	if count >= config.Goal then
		for _, player in PLS:GetPlayers() do
			reward(player, config.Reward, 'Challenge')
		end

		celebrateAll('CHALLENGE COMPLETE!', 'EVERYONE GETS +'..INT_UTILS.FormatNumber(config.Reward)..' DIRHAMS!')
		nextChallenge()
	end
end

local function clearPrompts()
	for _, prompt in prompts do
		prompt:Destroy()
	end

	table.clear(prompts)
	table.clear(likes)
end

local function openHouse()
	clearPrompts()

	for _, lot in getLots() do
		local part = getBoardPart(lot)

		if not part or countFloors(lot) == 0 then
			continue
		end

		local prompt = Instance.new('ProximityPrompt')
		prompt.ActionText = 'LIKE THIS HOUSE'
		prompt.ObjectText = 'OPEN HOUSE'
		prompt.HoldDuration = 0.3
		prompt.MaxActivationDistance = 14
		prompt.RequiresLineOfSight = false
		prompt.Parent = part

		likes[lot] = {}
		lot:SetAttribute('Likes', 0)
		table.insert(prompts, prompt)

		prompt.Triggered:Connect(function(Player)
			local voters = likes[lot]

			if not voters or voters[Player] or PRO_UTILS.GetOwner(lot) == Player then
				return
			end

			voters[Player] = true
			lot:SetAttribute('Likes', (lot:GetAttribute('Likes') or 0) + 1)
			notify(Player, 'YOU LIKED THIS HOUSE!', Color3.fromRGB(255, 120, 190))

			local owner = PRO_UTILS.GetOwner(lot)

			if owner then
				notify(owner, 'SOMEONE LIKED YOUR HOUSE!', Color3.fromRGB(255, 120, 190))
			end
		end)
	end
end

local function closeOpenHouse()
	local config = EVT_CONFIGS.Timed.OpenHouse
	local ranked = {}
	local seen: {[Player]: boolean} = {}

	for lot in likes do
		local owner = PRO_UTILS.GetOwner(lot)

		if owner then
			table.insert(ranked, {Owner = owner, Points = (lot:GetAttribute('Likes') or 0) * 10 + (lot:GetAttribute('Score') or 0) / 10})
		end
	end

	table.sort(ranked, function(A, B)
		return A.Points > B.Points
	end)

	local place = 0

	for _, entry in ranked do
		if seen[entry.Owner] then
			continue
		end

		seen[entry.Owner] = true
		place += 1

		if place > #config.Prizes then
			break
		end

		reward(entry.Owner, config.Prizes[place], 'OpenHouse')
		entry.Owner:SetAttribute('Prize'..config.Trophies[place], true)
		RPS.Remotes.InterfaceService.Celebrate:FireClient(entry.Owner, 'OPEN HOUSE #'..place..'!', '+'..INT_UTILS.FormatNumber(config.Prizes[place])..' DIRHAMS AND A TROPHY IN THE SHOP!')
	end

	for lot in likes do
		lot:SetAttribute('Likes', nil)
	end

	clearPrompts()
end

local function startEvent(Id: string)
	local config = EVT_CONFIGS.Timed[Id]
	local text = config.Text

	if Id == 'ThemeRush' then
		local styles = {}

		for styleId, style in STL_CONFIGS.Styles do
			if not style.Hidden then
				table.insert(styles, styleId)
			end
		end

		local theme = styles[random:NextInteger(1, #styles)]

		RPS:SetAttribute('EventTheme', theme)
		text = string.format(text, string.upper(STL_CONFIGS.Styles[theme].Name))
	else
		RPS:SetAttribute('EventTheme', nil)
	end

	RPS:SetAttribute('EventText', text)
	RPS:SetAttribute('EventEnds', WKS:GetServerTimeNow() + config.Duration)
	RPS:SetAttribute('Event', Id)

	if Id == 'OpenHouse' then
		openHouse()
	end

	celebrateAll(config.Name..'!', text)
	HSE_Server:RefreshAll()

	task.wait(config.Duration)

	if Id == 'OpenHouse' then
		closeOpenHouse()
	end

	RPS:SetAttribute('Event', nil)
	RPS:SetAttribute('EventEnds', nil)
	RPS:SetAttribute('EventText', nil)
	RPS:SetAttribute('EventTheme', nil)

	HSE_Server:RefreshAll()
end

local function rollSurprise(Lot: Instance, Owner: Player)
	local now = WKS:GetServerTimeNow()
	local at = Lot:GetAttribute('SurpriseAt')

	if typeof(at) ~= 'number' then
		local range = EVT_CONFIGS.SurpriseDelay
		Lot:SetAttribute('SurpriseAt', (Lot:GetAttribute('JobStart') or now) + random:NextInteger(range[1], range[2]))
		return
	end

	if now < at then
		return
	end

	Lot:SetAttribute('SurpriseRolled', true)

	if random:NextNumber() > EVT_CONFIGS.SurpriseChance then
		return
	end

	local wishes = JOB_UTILS.GetWishes(Lot)
	local pool = {}

	for id in EVT_CONFIGS.Surprises do
		if not table.find(wishes, id) then
			table.insert(pool, id)
		end
	end

	local id = pool[random:NextInteger(1, #pool)]

	Lot:SetAttribute('JobSurprise', id)
	HSE_Server:Queue(Lot)
	RPS.Remotes.InterfaceService.Celebrate:FireClient(Owner, 'CLIENT SURPRISE!', EVT_CONFIGS.Surprises[id].Text..' FOR +30% CASH!')
end

local function inspect(Lot: Instance, Owner: Player)
	local now = WKS:GetServerTimeNow()
	local last = Lot:GetAttribute('InspectedAt') or Lot:GetAttribute('JobStart') or now

	if now - last < EVT_CONFIGS.InspectorDelay or countFloors(Lot) < EVT_CONFIGS.InspectorTiles then
		return
	end

	local _, _, _, _, _, _, _, report = JOB_UTILS.Evaluate(Lot)

	if not report then
		return
	end

	local fails = {}

	for _, aspect in report.Aspects do
		local need = EVT_CONFIGS.InspectorNeeds[aspect.Id]

		if need and aspect.Score < need then
			table.insert(fails, aspect.Tip)
		end
	end

	Lot:SetAttribute('InspectedAt', now)

	if #fails == 0 then
		Lot:SetAttribute('Inspected', 'Pass')
		HSE_Server:Queue(Lot)
		RPS.Remotes.InterfaceService.Celebrate:FireClient(Owner, 'INSPECTOR APPROVED!', 'GREAT WORK! +10% SELL BONUS')
	else
		Lot:SetAttribute('Inspected', 'Fix')
		notify(Owner, 'INSPECTOR SAYS: '..fails[1], Color3.fromRGB(255, 170, 70))
	end
end

local function watchJobs()
	for _, lot in getLots() do
		local typeId = lot:GetAttribute('JobType')
		local owner = PRO_UTILS.GetOwner(lot)

		if typeof(typeId) ~= 'string' or not owner or lot:GetAttribute('State') == 'Rented' then
			continue
		end

		local jobType = JOB_CONFIGS.Types[typeId]

		if not jobType or typeId == 'Free' then
			continue
		end

		if lot:GetAttribute('SurpriseRolled') ~= true then
			rollSurprise(lot, owner)
		end

		if lot:GetAttribute('Inspected') ~= 'Pass' then
			inspect(lot, owner)
		end
	end
end

function EventServiceServer:Init()
	updateSeasons()
	nextChallenge()

	HSE_SSignals.Completed:Connect(function(Player, Info)
		progressChallenge(Player, Info)
	end)

	task.spawn(function()
		while true do
			task.wait(10)
			watchJobs()
		end
	end)

	task.spawn(function()
		while true do
			task.wait(3600)
			updateSeasons()
		end
	end)

	task.spawn(function()
		local last: string? = nil

		task.wait(random:NextInteger(EVT_CONFIGS.FirstDelay[1], EVT_CONFIGS.FirstDelay[2]))

		while true do
			local pool = {}

			for _, id in EVT_CONFIGS.Order do
				if id ~= last then
					table.insert(pool, id)
				end
			end

			last = pool[random:NextInteger(1, #pool)]
			startEvent(last :: string)
			task.wait(random:NextInteger(EVT_CONFIGS.Gap[1], EVT_CONFIGS.Gap[2]))
		end
	end)
end

return EventServiceServer
