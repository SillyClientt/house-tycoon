--!strict
local SocialServiceServer = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local DSS = game:GetService('DataStoreService')
local WKS = game:GetService('Workspace')
local GPS = game:GetService('GroupService')
local HTP = game:GetService('HttpService')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local ANL_SSignals = require(SSG.Modules.Services.AnalyticsService.AnalyticsServerSignals)
local PLT_SSignals = require(SSG.Modules.Services.PlotService.PlotServerSignals)
local PLT_Server = require(SSG.Modules.Services.PlotService.PlotServiceServer)
local DLY_Server = require(SSG.Modules.Services.DailyService.DailyServiceServer)
local SOC_CONFIGS = require(RPS.Modules.Configs.SocialConfigs)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local ICN_CONFIGS = require(RPS.Modules.Configs.IconConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local Invites = require(script.Parent.Invites)
local RentNotify = require(script.Parent.RentNotify)

local stores: {[string]: OrderedDataStore} = {}
local names: {[number]: string} = {}
local ready: {[Player]: boolean} = {}
local lastGroupCheck: {[Player]: number} = {}

local function today(): number
	return math.floor(os.time() / 86400)
end

local function getName(UserId: number): string
	if names[UserId] then
		return names[UserId]
	end

	local ok, name = pcall(PLS.GetNameFromUserIdAsync, PLS, UserId)
	names[UserId] = if ok then name else 'BUILDER'

	return names[UserId]
end

local function label(Parent: Instance, Props: {[string]: any}): TextLabel
	local new = Instance.new('TextLabel')
	new.BackgroundTransparency = 1
	new.Font = Enum.Font.LuckiestGuy
	new.TextScaled = true
	new.TextColor3 = Color3.new(1, 1, 1)

	for key, value in Props do
		(new :: any)[key] = value
	end

	local stroke = Instance.new('UIStroke')
	stroke.Thickness = 3
	stroke.Color = THEME.Ink
	stroke.Parent = new

	new.Parent = Parent

	return new
end

local function getWeek(): number
	return math.floor((os.time() - 4 * 86400) / 604800)
end

local function getStore(Name: string): OrderedDataStore?
	if stores[Name] then
		return stores[Name]
	end

	local ok, store = pcall(DSS.GetOrderedDataStore, DSS, Name)

	if ok then
		stores[Name] = store
		return store
	end

	return nil
end

local function getStoreName(Config: {[string]: any}, Period: string): string
	if Period == 'Week' then
		return Config.Store..' W'..getWeek()
	elseif Period == 'Day' then
		return Config.Store..' D'..today()
	end

	return Config.Store
end

local function getScore(Player: Player, Stat: string): number
	local value = DAT_Server:get(Player, Stat)

	return if typeof(value) == 'number' then math.floor(value) else 0
end

local function getBases(Player: Player): {[string]: any}
	local bases = DAT_Server:get(Player, 'Boards')
	local changed = false

	if typeof(bases) ~= 'table' then
		bases = {}
		changed = true
	end

	for period, number in {Day = today(), Week = getWeek()} do
		if bases[period] ~= number or typeof(bases[period..'Base']) ~= 'table' then
			local base = {}

			for _, config in SOC_CONFIGS.Boards do
				base[config.Stat] = getScore(Player, config.Stat)
			end

			bases[period] = number
			bases[period..'Base'] = base
			changed = true
		end
	end

	if changed then
		DAT_Server:set(Player, 'Boards', bases, true)
	end

	return bases
end

local function submit(Player: Player)
	if not ready[Player] or not DAT_Server:hasProfile(Player) then
		return
	end

	local key = tostring(Player.UserId)
	local bases = getBases(Player)

	for _, config in SOC_CONFIGS.Boards do
		local total = getScore(Player, config.Stat)

		for _, period in SOC_CONFIGS.Periods do
			local base = if period.Id == 'All' then 0 else (bases[period.Id..'Base'][config.Stat] or total)
			local score = total - base
			local store = getStore(getStoreName(config, period.Id))

			if store and score > 0 then
				task.spawn(pcall, store.SetAsync, store, key, score)
			end
		end
	end
end

local function refreshBoard(Config: {[string]: any})
	local holder = WKS.Map:FindFirstChild('Leaderboards')
	local model = holder and holder:FindFirstChild(Config.Id)
	local screen = model and model:FindFirstChild('Screen')

	if not screen then
		return
	end

	for _, period in SOC_CONFIGS.Periods do
		local store = getStore(getStoreName(Config, period.Id))

		if not store then
			continue
		end

		local ok, pages = pcall(store.GetSortedAsync, store, false, SOC_CONFIGS.BoardSize)

		if not ok then
			continue
		end

		local list = {}

		for _, entry in pages:GetCurrentPage() do
			table.insert(list, {getName(tonumber(entry.key) or 0), entry.value})
		end

		screen:SetAttribute(period.Id, HTP:JSONEncode(list))
	end
end

local function inGroup(Player: Player, Fresh: boolean): boolean
	if not Fresh then
		local ok, member = pcall(Player.IsInGroup, Player, SOC_CONFIGS.GroupId)
		return ok and member == true
	end

	local ok, groups = pcall(GPS.GetGroupsAsync, GPS, Player.UserId)

	if not ok then
		return false
	end

	for _, group in groups do
		if group.Id == SOC_CONFIGS.GroupId then
			return true
		end
	end

	return false
end

local function checkGroup(Player: Player, Fresh: boolean)
	if not inGroup(Player, Fresh) then
		return
	end

	Player:SetAttribute('GroupMember', true)

	if DAT_Server:hasProfile(Player) and DAT_Server:get(Player, 'Group') ~= true then
		DAT_Server:set(Player, 'Group', true, true)
		ANL_SSignals.Track:Fire(Player, 'GroupJoined')
		RPS.Remotes.InterfaceService.Celebrate:FireClient(Player, 'THANK YOU!', 'YOU NOW EARN +'..math.floor(SOC_CONFIGS.GroupBonus * 100)..'% DIRHAMS FROM EVERY HOUSE!')
	end
end

local function likeSign(Plot: Model): BasePart?
	local pad = Plot:FindFirstChild('ClaimPad') :: BasePart?

	if not pad then
		return nil
	end

	local sign = Plot:FindFirstChild('LikeSign') :: BasePart?

	if sign then
		return sign
	end

	local post = Instance.new('Part')
	post.Name = 'LikeSign'
	post.Anchored = true
	post.CanCollide = false
	post.Size = Vector3.new(1, 7, 1)
	post.CFrame = pad.CFrame * CFrame.new(pad.Size.X / 2 + 5, 3.5 - pad.Size.Y / 2, 0)
	post.Color = Color3.fromRGB(150, 104, 68)
	post.Material = Enum.Material.Wood
	post.Parent = Plot

	-- sized in studs (not pixels) and sitting right on top of the post, so it stays on the post up close
	local billboard = Instance.new('BillboardGui')
	billboard.Name = 'Likes'
	billboard.Size = UDim2.fromScale(3.6, 1.6)
	billboard.StudsOffset = Vector3.new(0, post.Size.Y / 2 + 0.9, 0)
	billboard.MaxDistance = 90
	billboard.Parent = post

	local card = Instance.new('Frame')
	card.Size = UDim2.fromScale(1, 1)
	card.Parent = billboard
	INT_UTILS.Skin(card, THEME.Colors.Berry, 16, 8)

	local icon = Instance.new('ImageLabel')
	icon.BackgroundTransparency = 1
	icon.Image = ICN_CONFIGS.Star
	icon.Size = UDim2.fromScale(0.38, 0.86)
	icon.Position = UDim2.fromScale(0.04, 0.07)
	icon.ZIndex = 4
	icon.Parent = card

	local ratio = Instance.new('UIAspectRatioConstraint')
	ratio.AspectRatio = 1
	ratio.Parent = icon

	label(card, {Name = 'Count', Text = '0', Size = UDim2.fromScale(0.52, 0.7), Position = UDim2.fromScale(0.42, 0.15), ZIndex = 4})

	local prompt = Instance.new('ProximityPrompt')
	prompt.Name = 'LikePrompt'
	prompt.ActionText = 'Like Street'
	prompt.ObjectText = 'Street'
	prompt.HoldDuration = 0.4
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Parent = post

	return post
end

local function showLikes(Plot: Model, Owner: Player?)
	local sign = likeSign(Plot)

	if not sign then
		return
	end

	local count = sign:FindFirstChild('Count', true) :: TextLabel?
	local prompt = sign:FindFirstChild('LikePrompt') :: ProximityPrompt?

	if count then
		count.Text = INT_UTILS.FormatNumber(if Owner and DAT_Server:hasProfile(Owner) then getScore(Owner, 'Likes') else 0)
	end

	if prompt then
		prompt.Enabled = Owner ~= nil
		prompt.ObjectText = if Owner then string.upper(Owner.DisplayName)..'\'S STREET' else 'Street'
	end

	sign.Transparency = if Owner then 0 else 1

	local billboard = sign:FindFirstChild('Likes') :: BillboardGui?

	if billboard then
		billboard.Enabled = Owner ~= nil
	end
end

local function like(Player: Player, Plot: Model)
	local ownerId = Plot:GetAttribute('Owner')
	local owner = if typeof(ownerId) == 'number' then PLS:GetPlayerByUserId(ownerId) else nil

	if not owner or owner == Player or not ready[Player] or not ready[owner] then
		return
	end

	local key = tostring(ownerId)
	local liked = DAT_Server:get(Player, 'Liked') or {}

	if liked[key] == today() then
		RPS.Remotes.InterfaceService.Notify:FireClient(Player, 'YOU ALREADY LIKED THIS STREET TODAY!', Color3.fromRGB(255, 90, 90), 'Error')
		return
	end

	DAT_Server:set(Player, {'Liked', key}, today(), true)
	DAT_Server:update(owner, 'Likes', function(Old)
		return (Old or 0) + 1
	end)

	ECN_SSignals.Reward:Fire(Player, {Dirhams = SOC_CONFIGS.LikeReward, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, 'Like')
	ECN_SSignals.Reward:Fire(owner, {Dirhams = SOC_CONFIGS.LikeOwnerReward, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, 'Liked')
	DLY_Server:Track(Player, 'Like', 1)

	RPS.Remotes.InterfaceService.Notify:FireClient(Player, 'YOU LIKED '..string.upper(owner.DisplayName)..'\'S STREET! +'..SOC_CONFIGS.LikeReward, Color3.fromRGB(90, 255, 120), 'ClaimReward')
	RPS.Remotes.InterfaceService.Notify:FireClient(owner, string.upper(Player.DisplayName)..' LIKED YOUR STREET! +'..SOC_CONFIGS.LikeOwnerReward, Color3.fromRGB(255, 150, 200), 'ClaimReward')

	showLikes(Plot, owner)
end

local function visit(Player: Player, TargetId: any)
	if typeof(TargetId) ~= 'number' then
		return
	end

	local target = PLS:GetPlayerByUserId(TargetId)
	local plot = target and PLT_Server:GetPlot(target)
	local pad = plot and plot:FindFirstChild('ClaimPad') :: BasePart?
	local character = Player.Character

	if not pad or not character then
		return
	end

	character:PivotTo(pad.CFrame * CFrame.new(0, 5, 0))
end

function SocialServiceServer:Init()
	local holder = WKS.Map:FindFirstChild('Leaderboards')

	for _, model in if holder then holder:GetChildren() else {} do
		local screen = model:FindFirstChild('Screen')
		local old = screen and screen:FindFirstChild('Board')

		if old then
			old:Destroy()
		end
	end

	for _, plot in WKS.Plots:GetChildren() do
		if plot:IsA('Model') then
			local sign = likeSign(plot)
			local prompt = sign and sign:FindFirstChild('LikePrompt') :: ProximityPrompt?

			if prompt then
				prompt.Triggered:Connect(function(Player)
					like(Player, plot)
				end)
			end

			showLikes(plot, nil)
		end
	end

	PLT_SSignals.Claimed:Connect(function(Player, Plot)
		showLikes(Plot, Player)
	end)

	PLT_SSignals.Released:Connect(function(Plot)
		showLikes(Plot, nil)
	end)

	ECN_SSignals.Reward:Connect(function(Player, Values, Tag)
		if Tag ~= 'Store' and ready[Player] and typeof(Values.Dirhams) == 'number' and Values.Dirhams > 0 then
			DAT_Server:update(Player, 'Earned', function(Old)
				return (Old or 0) + Values.Dirhams
			end)
		end
	end)

	RPS.Remotes.SocialService.Visit.OnServerEvent:Connect(visit)

	RPS.Remotes.SocialService.GroupCheck.OnServerEvent:Connect(function(Player)
		if os.clock() - (lastGroupCheck[Player] or 0) < 3 then
			return
		end

		lastGroupCheck[Player] = os.clock()
		checkGroup(Player, true)
	end)

	local function added(Player: Player)
		DAT_Server:waitForData(Player)

		if Player.Parent == PLS then
			ready[Player] = true
			checkGroup(Player, false)
			task.spawn(Invites.Joined, Player)
		end
	end

	PLS.PlayerAdded:Connect(added)

	for _, player in PLS:GetPlayers() do
		task.spawn(added, player)
	end

	RentNotify:Init()

	DAT_Server:addPlayerRemovingCallback(function(Player)
		submit(Player)
		ready[Player] = nil
		lastGroupCheck[Player] = nil
	end)

	task.spawn(function()
		while true do
			for _, player in PLS:GetPlayers() do
				submit(player)
			end

			for _, config in SOC_CONFIGS.Boards do
				refreshBoard(config)
			end

			task.wait(SOC_CONFIGS.RefreshEvery)
		end
	end)
end

return SocialServiceServer
