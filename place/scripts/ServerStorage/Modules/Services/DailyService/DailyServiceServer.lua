--!strict
local DailyServiceServer = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local HTS = game:GetService('HttpService')

--// Modules
local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local HSE_SSignals = require(SSG.Modules.Services.HouseService.HouseServerSignals)
local DLY_CONFIGS = require(RPS.Modules.Configs.DailyConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local BUILD_TAGS = {Walls = true, Floors = true, Roofs = true, Openings = true}

local ready: {[Player]: boolean} = {}
local granting: {[Player]: boolean} = {}

local function today(): number
	return math.floor(os.time() / 86400)
end

local function getQuest(Id: string): {[string]: any}?
	for _, quest in DLY_CONFIGS.Quests do
		if quest.Id == Id then
			return quest
		end
	end

	return nil
end

local function pay(Player: Player, Amount: number)
	granting[Player] = true
	ECN_SSignals.Reward:Fire(Player, {Dirhams = Amount, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, 'Daily')
	granting[Player] = nil
end

local function publish(Player: Player)
	local daily = DAT_Server:get(Player, 'Daily') or {}
	local quests = DAT_Server:get(Player, 'Quests') or {}

	Player:SetAttribute('DailyStreak', daily.Streak or 1)
	Player:SetAttribute('DailyClaimed', daily.Claimed == true)
	Player:SetAttribute('Quests', HTS:JSONEncode(quests.List or {}))
	Player:SetAttribute('QuestBonus', quests.Bonus == true)
end

local function rollQuests(Player: Player, Day: number)
	local rng = Random.new(Day * 7919 + Player.UserId % 100000)
	local pool = table.clone(DLY_CONFIGS.Quests)
	local list = {}

	for _ = 1, DLY_CONFIGS.QuestCount do
		local quest = table.remove(pool, rng:NextInteger(1, #pool))
		table.insert(list, {Id = quest.Id, Progress = 0, Claimed = false})
	end

	DAT_Server:set(Player, 'Quests', {Day = Day, List = list, Bonus = false})
end

local function refreshDay(Player: Player)
	local day = today()
	local daily = DAT_Server:get(Player, 'Daily') or {}

	if daily.Day ~= day then
		local streak = if daily.Day == day - 1 then (daily.Streak or 0) + 1 else 1

		DAT_Server:set(Player, 'Daily', {Day = day, Streak = streak, Claimed = false})
	end

	local quests = DAT_Server:get(Player, 'Quests') or {}

	if quests.Day ~= day then
		rollQuests(Player, day)
	end

	publish(Player)
end

local function progress(Player: Player, Watch: string, Amount: number)
	if not ready[Player] or not DAT_Server:hasProfile(Player) then
		return
	end

	local quests = DAT_Server:get(Player, 'Quests') or {}

	if quests.Day ~= today() then
		refreshDay(Player)
		quests = DAT_Server:get(Player, 'Quests')
	end

	local changed = false

	for index, entry in quests.List or {} do
		local quest = getQuest(entry.Id)

		if quest and quest.Watch == Watch and entry.Progress < quest.Goal then
			local value = math.min(quest.Goal, entry.Progress + Amount)

			DAT_Server:set(Player, {'Quests', 'List', index, 'Progress'}, value, true)
			changed = true

			if value >= quest.Goal then
				RPS.Remotes.InterfaceService.Notify:FireClient(Player, 'QUEST DONE! CLAIM IT IN DAILY', Color3.fromRGB(90, 255, 120), 'ClaimReward')
			end
		end
	end

	if changed then
		publish(Player)
	end
end

local function claimStreak(Player: Player)
	local daily = DAT_Server:get(Player, 'Daily') or {}

	if daily.Day ~= today() or daily.Claimed then
		return
	end

	local index = ((daily.Streak or 1) - 1) % #DLY_CONFIGS.Streak + 1
	local reward = DLY_CONFIGS.Streak[index]

	DAT_Server:set(Player, {'Daily', 'Claimed'}, true, true)
	pay(Player, reward.Dirhams)

	if reward.Prize then
		Player:SetAttribute('Prize'..reward.Prize, true)
		DAT_Server:set(Player, {'Prizes', reward.Prize}, true, true)
	end

	publish(Player)
	RPS.Remotes.InterfaceService.Celebrate:FireClient(Player, 'DAY '..(daily.Streak or 1)..' STREAK!', '+'..INT_UTILS.FormatNumber(reward.Dirhams)..' DIRHAMS'..(if reward.Prize then ' + STREAK TROPHY' else ''))
end

local function claimQuest(Player: Player, Index: any)
	local quests = DAT_Server:get(Player, 'Quests') or {}
	local entry = typeof(Index) == 'number' and quests.List and quests.List[Index]
	local quest = entry and getQuest(entry.Id)

	if not entry or not quest or entry.Claimed or entry.Progress < quest.Goal then
		return
	end

	DAT_Server:set(Player, {'Quests', 'List', Index, 'Claimed'}, true, true)
	pay(Player, quest.Reward)

	local allDone = true

	for _, other in DAT_Server:get(Player, 'Quests').List do
		if not other.Claimed then
			allDone = false
		end
	end

	if allDone and not quests.Bonus then
		DAT_Server:set(Player, {'Quests', 'Bonus'}, true, true)
		pay(Player, DLY_CONFIGS.AllDoneBonus)
		RPS.Remotes.InterfaceService.Celebrate:FireClient(Player, 'ALL QUESTS DONE!', '+'..INT_UTILS.FormatNumber(quest.Reward + DLY_CONFIGS.AllDoneBonus)..' DIRHAMS')
	else
		RPS.Remotes.InterfaceService.Celebrate:FireClient(Player, 'QUEST COMPLETE!', '+'..INT_UTILS.FormatNumber(quest.Reward)..' DIRHAMS')
	end

	publish(Player)
end

function DailyServiceServer:Track(Player: Player, Watch: string, Amount: number)
	progress(Player, Watch, Amount)
end

function DailyServiceServer:Init()
	local remotes = RPS.Remotes.DailyService

	HSE_SSignals.Completed:Connect(function(Player, Info)
		progress(Player, 'Completed', 1)

		if (Info.Stars or 0) >= 4 then
			progress(Player, 'Stars', 1)
		end
	end)

	ECN_SSignals.Reward:Connect(function(Player, Values, Tag)
		if granting[Player] or Tag == 'Store' then
			return
		end

		if Tag == 'Rent' then
			progress(Player, 'Rent', 1)
		end

		if Tag == 'Sell' or Tag == 'Rent' then
			progress(Player, 'Earn', Values.Dirhams or 0)
		end
	end)

	ECN_SSignals.Deduct:Connect(function(Player, _, Tag)
		if Tag == 'Furniture' then
			progress(Player, 'Furniture', 1)
		elseif Tag == 'Paint' then
			progress(Player, 'Paint', 1)
		elseif BUILD_TAGS[Tag] then
			progress(Player, 'Build', 1)
		end
	end)

	remotes.ClaimStreak.OnServerEvent:Connect(function(Player)
		if ready[Player] then
			refreshDay(Player)
			claimStreak(Player)
		end
	end)

	remotes.ClaimQuest.OnServerEvent:Connect(function(Player, Index)
		if ready[Player] then
			claimQuest(Player, Index)
		end
	end)

	local function added(Player: Player)
		DAT_Server:waitForData(Player)

		if Player.Parent == PLS then
			refreshDay(Player)
			ready[Player] = true
		end
	end

	PLS.PlayerAdded:Connect(added)

	PLS.PlayerRemoving:Connect(function(Player)
		ready[Player] = nil
		granting[Player] = nil
	end)

	for _, player in PLS:GetPlayers() do
		task.spawn(added, player)
	end

	task.spawn(function()
		while true do
			task.wait(60)

			for player in ready do
				local daily = DAT_Server:get(player, 'Daily') or {}

				if daily.Day ~= today() then
					refreshDay(player)
				end
			end
		end
	end)
end

return DailyServiceServer
