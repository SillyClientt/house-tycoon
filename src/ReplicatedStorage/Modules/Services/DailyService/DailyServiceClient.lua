--!strict
local DailyServiceClient = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local HTS = game:GetService('HttpService')

--// Modules
local DLY_CONFIGS = require(RPS.Modules.Configs.DailyConfigs)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local ICN_CONFIGS = require(RPS.Modules.Configs.IconConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local remotes = RPS.Remotes.DailyService

local window: Frame
local button: TextButton
local days: Frame
local quests: Frame
local dayTemplate: TextButton
local questTemplate: Frame

local function getQuest(Id: string): {[string]: any}?
	for _, quest in DLY_CONFIGS.Quests do
		if quest.Id == Id then
			return quest
		end
	end

	return nil
end

local function getList(): {{[string]: any}}
	local ok, list = pcall(HTS.JSONDecode, HTS, plr:GetAttribute('Quests') or '[]')

	return if ok and typeof(list) == 'table' then list else {}
end

local function hasReward(): boolean
	if plr:GetAttribute('DailyClaimed') == false then
		return true
	end

	for _, entry in getList() do
		local quest = getQuest(entry.Id)

		if quest and not entry.Claimed and entry.Progress >= quest.Goal then
			return true
		end
	end

	return false
end

local function clear(Parent: Instance, Keep: Instance)
	for _, child in Parent:GetChildren() do
		if child:IsA('GuiObject') and child ~= Keep then
			child:Destroy()
		end
	end
end

local function renderDays()
	clear(days, dayTemplate)

	local streak = plr:GetAttribute('DailyStreak') or 1
	local claimed = plr:GetAttribute('DailyClaimed') == true
	local today = (streak - 1) % #DLY_CONFIGS.Streak + 1

	for index, reward in DLY_CONFIGS.Streak do
		local done = index < today or (index == today and claimed)
		local isToday = index == today
		local tile = dayTemplate:Clone()
		local art = tile:WaitForChild('Art') :: ImageLabel

		tile.Name = 'Day'..index
		tile.LayoutOrder = index
		tile.Visible = true
		INT_UTILS.Skin(tile, if done then THEME.Colors.Plum elseif isToday then THEME.Colors.Sun else THEME.Colors.Sky, 14, 10);
		(tile:WaitForChild('Title') :: TextLabel).Text = 'DAY '..index;
		(tile:WaitForChild('Amount') :: TextLabel).Text = if done then 'DONE' else INT_UTILS.FormatNumber(reward.Dirhams)
		art.Image = ICN_CONFIGS[if reward.Prize then 'Trophy' elseif done then 'Star' else 'Coin']
		art.Rotation = if isToday then -8 else 0
		tile.Parent = days

		if isToday and not claimed then
			INT_UTILS.Bounce(tile)

			tile.Activated:Connect(function()
				remotes.ClaimStreak:FireServer()
			end)
		end
	end
end

local function renderQuests()
	clear(quests, questTemplate)

	for index, entry in getList() do
		local quest = getQuest(entry.Id)

		if quest then
			local done = entry.Progress >= quest.Goal
			local row = questTemplate:Clone()
			local bar = row:WaitForChild('Bar') :: Frame
			local fill = bar:WaitForChild('Fill') :: Frame
			local claim = row:WaitForChild('Claim') :: TextButton

			row.Name = 'Quest'..index
			row.LayoutOrder = index
			row.Visible = true;
			(row:WaitForChild('Art') :: ImageLabel).Image = ICN_CONFIGS[if done then 'Star' else 'Clipboard'];
			(row:WaitForChild('Title') :: TextLabel).Text = string.format(quest.Text, quest.Goal)
			fill.Size = UDim2.fromScale(math.clamp(entry.Progress / quest.Goal, 0.03, 1), 1)
			fill.BackgroundColor3 = if done then THEME.Colors.Leaf else THEME.Colors.Sky;
			(bar:WaitForChild('Amount') :: TextLabel).Text = INT_UTILS.FormatNumber(entry.Progress)..' / '..INT_UTILS.FormatNumber(quest.Goal)
			INT_UTILS.Skin(claim, if entry.Claimed then THEME.Colors.Plum elseif done then THEME.Colors.Leaf else THEME.Colors.Sky, 16, 10);
			(claim:WaitForChild('Label') :: TextLabel).Text = if entry.Claimed then 'CLAIMED' elseif done then 'CLAIM' else '+'..INT_UTILS.FormatNumber(quest.Reward)
			row.Parent = quests

			if done and not entry.Claimed then
				INT_UTILS.Bounce(claim)

				claim.Activated:Connect(function()
					remotes.ClaimQuest:FireServer(index)
				end)
			end
		end
	end
end

local function refresh()
	(button:FindFirstChild('Badge') :: Frame).Visible = hasReward()

	if window.Visible then
		renderDays()
		renderQuests()
	end
end

function DailyServiceClient:Init()
	local gui = plr:WaitForChild('PlayerGui'):WaitForChild('Daily')

	button = INT_UTILS.GetSideButton('Daily')
	window = gui:WaitForChild('Window') :: Frame

	local body = INT_UTILS.HookWindow(window)

	days = body:WaitForChild('Days') :: Frame
	quests = body:WaitForChild('Quests') :: Frame
	dayTemplate = days:WaitForChild('Day') :: TextButton
	questTemplate = quests:WaitForChild('Quest') :: Frame

	button.Activated:Connect(function()
		if window.Visible then
			window.Visible = false
		else
			INT_UTILS.Open(window)
			refresh()
		end
	end)

	for _, name in {'DailyStreak', 'DailyClaimed', 'Quests', 'QuestBonus'} do
		plr:GetAttributeChangedSignal(name):Connect(refresh)
	end

	refresh()

	task.delay(6, function()
		if plr:GetAttribute('DailyClaimed') == false and not window.Visible then
			INT_UTILS.Open(window)
			refresh()
		end
	end)
end

return DailyServiceClient
