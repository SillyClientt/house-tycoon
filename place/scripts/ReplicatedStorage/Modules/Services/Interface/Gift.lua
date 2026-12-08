--!strict
local Gift = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')

--// Modules
local GFT_CONFIGS = require(RPS.Modules.Configs.GiftConfigs)
local STR_CONFIGS = require(RPS.Modules.Configs.StoreConfigs)
local ICN_CONFIGS = require(RPS.Modules.Configs.IconConfigs)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local giftBtn = plrGui:WaitForChild('TopPills'):WaitForChild('TopBar'):WaitForChild('Gift') :: TextButton
local icon = giftBtn:WaitForChild('Icon') :: GuiObject
local timer = giftBtn:WaitForChild('Timer') :: TextLabel

local READY = Color3.fromRGB(90, 230, 110)
local WAITING = Color3.fromRGB(255, 255, 255)

local window: Frame
local tiles: Frame
local tileTemplate: TextButton
local nextTitle: TextLabel
local nextRow: Frame
local rowTitle: TextLabel
local nextFill: Frame
local nextAmount: TextLabel
local nextClaim: TextButton
local nextLabel: TextLabel
local claimShown: boolean? = nil

local function getPlayed(): number
	local played = plr:GetAttribute('GiftPlayed')
	local synced = plr:GetAttribute('GiftSync')

	if typeof(played) ~= 'number' or typeof(synced) ~= 'number' then
		return 0
	end

	return played + math.max(WKS:GetServerTimeNow() - synced, 0)
end

local function getClaimed(): {[number]: boolean}
	local claimed = {}

	for _, text in string.split(plr:GetAttribute('GiftClaimed') or '', ',') do
		local index = tonumber(text)

		if index then
			claimed[index] = true
		end
	end

	return claimed
end

local function getRewards(): {{[string]: number}}
	return GFT_CONFIGS.Days[plr:GetAttribute('GiftDay') or 1] or GFT_CONFIGS.Days[1]
end

local function getReady(): number?
	local played = getPlayed()
	local claimed = getClaimed()

	for index, minutes in GFT_CONFIGS.Minutes do
		if not claimed[index] and played >= minutes * 60 then
			return index
		end
	end

	return nil
end

local function getNext(): number?
	local played = getPlayed()

	for index, minutes in GFT_CONFIGS.Minutes do
		if played < minutes * 60 then
			return index
		end
	end

	return nil
end

local function formatTime(Seconds: number): string
	local whole = math.max(math.ceil(Seconds), 0)

	return string.format('%d:%02d', whole // 60, whole % 60)
end

local function rewardText(Reward: {[string]: number}): string
	if Reward.Boost then
		return '2X '..Reward.Boost..' MIN'
	end

	local amount = if plr:GetAttribute('PassBigGift') == true then Reward.Dirhams * STR_CONFIGS.BigGift else Reward.Dirhams

	return INT_UTILS.FormatNumber(amount)..' DH'
end

local function claim(Index: number)
	RPS.Remotes.GiftService.Claim:FireServer(Index)
end

local function renderTiles()
	for _, child in tiles:GetChildren() do
		if child:IsA('GuiObject') and child ~= tileTemplate then
			child:Destroy()
		end
	end

	local played = getPlayed()
	local claimed = getClaimed()

	for index, reward in getRewards() do
		local minutes = GFT_CONFIGS.Minutes[index]
		local done = claimed[index] == true
		local open = not done and played >= minutes * 60
		local tile = tileTemplate:Clone()
		local art = tile:WaitForChild('Art') :: ImageLabel

		tile.Name = 'Tile'..index
		tile.LayoutOrder = index
		tile.Visible = true
		INT_UTILS.Skin(tile, if done then THEME.Colors.Plum elseif open then THEME.Colors.Leaf else THEME.Colors.Sky, 14, 10);
		(tile:WaitForChild('Title') :: TextLabel).Text = minutes..' MIN';
		(tile:WaitForChild('Amount') :: TextLabel).Text = if done then 'CLAIMED' elseif open then 'CLAIM!' else rewardText(reward)
		art.Image = ICN_CONFIGS[if done then 'Star' elseif reward.Boost then 'Sparkle' else 'Cash']
		art.Rotation = if open then -8 else 0
		tile.Parent = tiles

		if open then
			INT_UTILS.Bounce(tile)

			tile.Activated:Connect(function()
				claim(index)
			end)
		end
	end
end

local function renderNext()
	local played = getPlayed()
	local nextIndex = getNext()
	local ready = getReady()

	rowTitle.Text = 'PLAYED TODAY: '..math.floor(played / 60)..' MIN'

	if nextIndex then
		local goal = GFT_CONFIGS.Minutes[nextIndex] * 60
		local start = if nextIndex > 1 then GFT_CONFIGS.Minutes[nextIndex - 1] * 60 else 0

		nextTitle.Text = 'NEXT GIFT AT '..GFT_CONFIGS.Minutes[nextIndex]..' MIN: '..rewardText(getRewards()[nextIndex])
		nextFill.Size = UDim2.fromScale(math.clamp((played - start) / (goal - start), 0.03, 1), 1)
		nextAmount.Text = formatTime(goal - played)..' LEFT'
	else
		nextTitle.Text = 'ALL GIFTS OPENED! NEW GIFTS TOMORROW'
		nextFill.Size = UDim2.fromScale(1, 1)
		nextAmount.Text = 'DONE'
	end

	if claimShown ~= (ready ~= nil) then
		claimShown = ready ~= nil
		nextLabel.Text = if ready then 'CLAIM' else 'WAIT'
		INT_UTILS.Skin(nextClaim, if ready then THEME.Colors.Leaf else THEME.Colors.Plum, 16, 10)
	end
end

local function refreshButton()
	local ready = getReady()
	local nextIndex = getNext()

	if ready then
		timer.Text = 'CLAIM!'
		timer.TextColor3 = READY
	elseif nextIndex then
		timer.Text = formatTime(GFT_CONFIGS.Minutes[nextIndex] * 60 - getPlayed())
		timer.TextColor3 = WAITING
	else
		timer.Text = 'DONE'
		timer.TextColor3 = WAITING
	end
end

local function hookWindow()
	local gui = plrGui:WaitForChild('Gifts')

	window = gui:WaitForChild('Window') :: Frame

	local body = INT_UTILS.HookWindow(window)

	tiles = body:WaitForChild('Tiles') :: Frame
	tileTemplate = tiles:WaitForChild('Tile') :: TextButton
	nextTitle = body:WaitForChild('NextTitle') :: TextLabel
	nextRow = body:WaitForChild('Next'):WaitForChild('Row') :: Frame
	rowTitle = nextRow:WaitForChild('Title') :: TextLabel
	nextFill = nextRow:WaitForChild('Bar'):WaitForChild('Fill') :: Frame
	nextAmount = nextRow:WaitForChild('Bar'):WaitForChild('Amount') :: TextLabel
	nextClaim = nextRow:WaitForChild('Claim') :: TextButton
	nextLabel = nextClaim:WaitForChild('Label') :: TextLabel

	tileTemplate.Visible = false
	INT_UTILS.Bounce(nextClaim)

	nextClaim.Activated:Connect(function()
		local ready = getReady()

		if ready then
			claim(ready)
		end
	end)
end

function Gift:Init()
	hookWindow()

	INT_UTILS.Bounce(giftBtn)
	INT_UTILS.Wobble(icon, 12, 4)

	giftBtn.Activated:Connect(function()
		if window.Visible then
			window.Visible = false
		else
			INT_UTILS.Open(window)
			renderTiles()
			renderNext()
		end
	end)

	for _, name in {'GiftClaimed', 'GiftDay', 'PassBigGift'} do
		plr:GetAttributeChangedSignal(name):Connect(function()
			if window.Visible then
				renderTiles()
			end
		end)
	end

	local lastReady: number? = nil

	task.spawn(function()
		while true do
			local ready = getReady()

			refreshButton()

			if window.Visible then
				renderNext()

				if ready ~= lastReady then
					renderTiles()
				end
			end

			lastReady = ready
			task.wait(0.5)
		end
	end)
end

return Gift
