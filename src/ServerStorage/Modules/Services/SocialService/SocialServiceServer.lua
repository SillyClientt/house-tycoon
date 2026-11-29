--!strict
local SocialServiceServer = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local DSS = game:GetService('DataStoreService')
local WKS = game:GetService('Workspace')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local PLT_SSignals = require(SSG.Modules.Services.PlotService.PlotServerSignals)
local PLT_Server = require(SSG.Modules.Services.PlotService.PlotServiceServer)
local DLY_Server = require(SSG.Modules.Services.DailyService.DailyServiceServer)
local SOC_CONFIGS = require(RPS.Modules.Configs.SocialConfigs)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local ICN_CONFIGS = require(RPS.Modules.Configs.IconConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local WHITE = Color3.new(1, 1, 1)

local stores: {[string]: OrderedDataStore} = {}
local names: {[number]: string} = {}
local rows: {[string]: {TextLabel}} = {}
local ready: {[Player]: boolean} = {}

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
	new.TextColor3 = WHITE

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

local function buildBoard(Config: {[string]: any})
	local holder = WKS.Map:FindFirstChild('Leaderboards')
	local model = holder and holder:FindFirstChild(Config.Id)
	local screen = model and model:FindFirstChild('Screen') :: BasePart?

	if not screen then
		return
	end

	local old = screen:FindFirstChild('Board')

	if old then
		old:Destroy()
	end

	local gui = Instance.new('SurfaceGui')
	gui.Name = 'Board'
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = screen

	local back = Instance.new('Frame')
	back.Size = UDim2.fromScale(1, 1)
	back.Parent = gui
	INT_UTILS.Skin(back, THEME.Colors.Night, 40, 20)

	local header = Instance.new('Frame')
	header.Size = UDim2.new(1, -60, 0.16, 0)
	header.Position = UDim2.new(0, 30, 0, 24)
	header.ZIndex = 3
	header.Parent = back
	INT_UTILS.Skin(header, THEME.Colors[Config.Color], 30, 18)

	local icon = INT_UTILS.Icon(header, Config.Icon, UDim2.fromScale(0.22, 1.5), UDim2.fromScale(-0.04, -0.25), -10)
	icon.ZIndex = 6
	label(header, {Text = Config.Name, Size = UDim2.new(0.76, 0, 0.7, 0), Position = UDim2.fromScale(0.2, 0.1), ZIndex = 6})

	rows[Config.Id] = {}

	for i = 1, SOC_CONFIGS.BoardSize do
		local row = label(back, {
			Text = '',
			Size = UDim2.new(1, -80, 0.07, 0),
			Position = UDim2.new(0, 40, 0.2 + (i - 1) * 0.078, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = if i == 1 then Color3.fromRGB(255, 215, 80) elseif i == 2 then Color3.fromRGB(220, 225, 240) elseif i == 3 then Color3.fromRGB(240, 160, 100) else WHITE,
			ZIndex = 4
		})

		table.insert(rows[Config.Id], row)
	end
end

local function getScore(Player: Player, Stat: string): number
	local value = DAT_Server:get(Player, Stat)

	return if typeof(value) == 'number' then math.floor(value) else 0
end

local function submit(Player: Player)
	if not ready[Player] or not DAT_Server:hasProfile(Player) then
		return
	end

	local key = tostring(Player.UserId)

	for _, config in SOC_CONFIGS.Boards do
		local store = stores[config.Id]
		local score = getScore(Player, config.Stat)

		if store and score > 0 then
			task.spawn(pcall, store.SetAsync, store, key, score)
		end
	end
end

local function refreshBoard(Config: {[string]: any})
	local store = stores[Config.Id]
	local list = rows[Config.Id]

	if not store or not list then
		return
	end

	local ok, pages = pcall(store.GetSortedAsync, store, false, SOC_CONFIGS.BoardSize)

	if not ok then
		return
	end

	local entries = pages:GetCurrentPage()

	for i, row in list do
		local entry = entries[i]

		if entry then
			row.Text = '#'..i..'  '..string.upper(getName(tonumber(entry.key) or 0))..'  -  '..INT_UTILS.FormatNumber(entry.value)
		else
			row.Text = '#'..i..'  ...'
		end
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

	local billboard = Instance.new('BillboardGui')
	billboard.Name = 'Likes'
	billboard.Size = UDim2.fromOffset(120, 54)
	billboard.StudsOffset = Vector3.new(0, 5, 0)
	billboard.MaxDistance = 90
	billboard.Parent = post

	local card = Instance.new('Frame')
	card.Size = UDim2.fromScale(1, 1)
	card.Parent = billboard
	INT_UTILS.Skin(card, THEME.Colors.Berry, 16, 8)

	local icon = Instance.new('ImageLabel')
	icon.BackgroundTransparency = 1
	icon.Image = ICN_CONFIGS.Star
	icon.Size = UDim2.fromOffset(44, 44)
	icon.Position = UDim2.fromOffset(-8, 2)
	icon.ZIndex = 4
	icon.Parent = card

	label(card, {Name = 'Count', Text = '0', Size = UDim2.new(1, -46, 0.7, 0), Position = UDim2.new(0, 40, 0.1, 0), ZIndex = 4})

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
	for _, config in SOC_CONFIGS.Boards do
		local ok, store = pcall(DSS.GetOrderedDataStore, DSS, config.Store)

		if ok then
			stores[config.Id] = store
		end

		buildBoard(config)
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

	local function added(Player: Player)
		DAT_Server:waitForData(Player)

		if Player.Parent == PLS then
			ready[Player] = true
		end
	end

	PLS.PlayerAdded:Connect(added)

	for _, player in PLS:GetPlayers() do
		task.spawn(added, player)
	end

	DAT_Server:addPlayerRemovingCallback(function(Player)
		submit(Player)
		ready[Player] = nil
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
