--!strict
local Profile = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')

--// Modules
local INT_CONFIGS = require(RPS.Modules.Configs.InterfaceConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local profile = hud:WaitForChild('Profile') :: Frame
local avatar = profile:WaitForChild('Avatar') :: ImageLabel
local badge = profile:WaitForChild('Badge') :: Frame
local level = badge:WaitForChild('Count') :: TextLabel
local nameLabel = profile:WaitForChild('PlayerName') :: TextLabel
local userLabel = profile:WaitForChild('User') :: TextLabel
local title = profile:WaitForChild('Title') :: Frame
local titleLabel = title:WaitForChild('Label') :: TextLabel
local bar = profile:WaitForChild('Bar') :: Frame
local fill = bar:WaitForChild('Fill') :: Frame
local count = bar:WaitForChild('Count') :: TextLabel

local lastRank = 0

local function getRank(Houses: number): number
	local rank = 1

	for index, info in INT_CONFIGS.Titles do
		if Houses >= info.Houses then
			rank = index
		end
	end

	return rank
end

local function refresh(Houses: number)
	local rank = getRank(Houses)
	local info = INT_CONFIGS.Titles[rank]
	local nextInfo = INT_CONFIGS.Titles[rank + 1]

	level.Text = tostring(rank)
	titleLabel.Text = info.Name
	title.BackgroundColor3 = info.Color

	if nextInfo then
		local progress = (Houses - info.Houses) / (nextInfo.Houses - info.Houses)

		count.Text = Houses..' / '..nextInfo.Houses..' HOUSES'
		TWS:Create(fill, TweenInfo.new(0.4, Enum.EasingStyle.Back), {Size = UDim2.fromScale(math.max(progress, 0.06), 1)}):Play()
	else
		count.Text = 'MAX LEVEL! '..Houses..' HOUSES'
		fill.Size = UDim2.fromScale(1, 1)
	end

	if lastRank ~= 0 and rank > lastRank then
		INT_UTILS.Pop(profile)
		INT_CSignals.Celebrate:Fire('LEVEL UP!', 'YOU ARE NOW A '..info.Name..'!', info.Color)
	end

	lastRank = rank
end

function Profile:Init()
	nameLabel.Text = plr.DisplayName
	userLabel.Text = '@'..plr.Name

	task.spawn(function()
		local ok, image = pcall(function()
			return PLS:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		end)

		if ok then
			avatar.Image = image
		end
	end)

	INT_UTILS.Wobble(badge, 8, 2)

	local leaderstats = plr:WaitForChild('leaderstats')
	local houses = leaderstats:WaitForChild('Houses') :: IntValue

	houses.Changed:Connect(refresh)
	refresh(houses.Value)
end

return Profile
