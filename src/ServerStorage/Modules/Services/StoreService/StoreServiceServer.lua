--!strict
local StoreServiceServer = {}

local PLS = game:GetService('Players')
local MPS = game:GetService('MarketplaceService')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local ANL_SSignals = require(SSG.Modules.Services.AnalyticsService.AnalyticsServerSignals)
local HSE_Server = require(SSG.Modules.Services.HouseService.HouseServiceServer)
local STR_CONFIGS = require(RPS.Modules.Configs.StoreConfigs)
local SOC_CONFIGS = require(RPS.Modules.Configs.SocialConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local MAX_RECEIPTS = 200
local GOLD = Color3.fromRGB(255, 205, 60)

local products: {[number]: {[string]: any}} = {}
local passes: {[number]: {[string]: any}} = {}

local function celebrate(Player: Player, Title: string, Text: string)
	RPS.Remotes.InterfaceService.Celebrate:FireClient(Player, Title, Text)
end

local function refreshMultiplier(Player: Player)
	local multiplier = 1
	local boost = Player:GetAttribute('BoostUntil')

	if Player:GetAttribute('PassDoubleCash') == true then
		multiplier *= 2
	end

	if typeof(boost) == 'number' and boost > os.time() then
		multiplier *= 2
	end

	if Player.MembershipType == Enum.MembershipType.Premium then
		multiplier += STR_CONFIGS.PremiumBonus
	end

	if Player:GetAttribute('GroupMember') == true then
		multiplier += SOC_CONFIGS.GroupBonus
	end

	Player:SetAttribute('CashMultiplier', multiplier)
end

local function tagVip(Character: Model?)
	local head = Character and Character:WaitForChild('Head', 10)

	if not head or head:FindFirstChild('VipTag') then
		return
	end

	local tag = Instance.new('BillboardGui')
	tag.Name = 'VipTag'
	tag.Size = UDim2.fromOffset(90, 30)
	tag.StudsOffset = Vector3.new(0, 2.6, 0)
	tag.AlwaysOnTop = false
	tag.MaxDistance = 80

	local label = Instance.new('TextLabel')
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = GOLD
	label.Font = Enum.Font.LuckiestGuy
	label.Text = 'VIP'
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = tag

	local corner = Instance.new('UICorner')
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = label

	local stroke = Instance.new('UIStroke')
	stroke.Thickness = 2
	stroke.Color = Color3.fromRGB(42, 30, 63)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = label

	local textStroke = Instance.new('UIStroke')
	textStroke.Thickness = 2
	textStroke.Color = Color3.fromRGB(42, 30, 63)
	textStroke.Parent = label

	tag.Parent = head
end

local function unlockPass(Player: Player, Id: string, Save: boolean)
	Player:SetAttribute('Pass'..Id, true)

	if Save and DAT_Server:hasProfile(Player) then
		DAT_Server:set(Player, {'Passes', Id}, true, true)
	end

	refreshMultiplier(Player)

	if Id == 'VIP' and Player.Character then
		task.spawn(tagVip, Player.Character)
	end
end

local function trimReceipts(Player: Player)
	local receipts = DAT_Server:get(Player, 'Receipts') or {}
	local list = {}

	for id, at in receipts do
		table.insert(list, {Id = id, At = at})
	end

	if #list <= MAX_RECEIPTS then
		return
	end

	table.sort(list, function(A, B)
		return A.At < B.At
	end)

	for i = 1, #list - MAX_RECEIPTS do
		DAT_Server:set(Player, {'Receipts', list[i].Id}, nil, true)
	end
end

local function addBoost(Player: Player, Minutes: number)
	local current = Player:GetAttribute('BoostUntil')
	local start = if typeof(current) == 'number' and current > os.time() then current else os.time()
	local ends = start + Minutes * 60

	Player:SetAttribute('BoostUntil', ends)
	DAT_Server:set(Player, {'Store', 'BoostUntil'}, ends, true)
	refreshMultiplier(Player)

	task.delay(ends - os.time() + 1, function()
		if Player.Parent == PLS then
			refreshMultiplier(Player)
		end
	end)
end

local function grant(Player: Player, Config: {[string]: any})
	if Config.Dirhams then
		ECN_SSignals.Reward:Fire(Player, {Dirhams = Config.Dirhams, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.IAP}, 'Store')
	end

	if Config.Prize then
		Player:SetAttribute('Prize'..Config.Prize, true)
		DAT_Server:set(Player, {'Prizes', Config.Prize}, true, true)
	end

	if Config.Once then
		Player:SetAttribute('Bought'..Config.Id, true)
		DAT_Server:set(Player, {'Store', Config.Id}, true, true)
	end

	if Config.Minutes then
		addBoost(Player, Config.Minutes)
	end

	if Config.RentDays then
		local paid = HSE_Server:PayRentFor(Player, Config.RentDays)

		if paid <= 0 then
			ECN_SSignals.Reward:Fire(Player, {Dirhams = 2500, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.IAP}, 'Store')
		end
	end

	if Config.NewClients then
		HSE_Server:NewOffersFor(Player)
	end

	celebrate(Player, 'THANK YOU!', Config.Name..(if Config.Dirhams then '  +'..INT_UTILS.FormatNumber(Config.Dirhams)..' DIRHAMS' else ''))
end

local function processReceipt(Info: {[string]: any}): Enum.ProductPurchaseDecision
	local player = PLS:GetPlayerByUserId(Info.PlayerId)
	local config = products[Info.ProductId]

	if not player or not config or not DAT_Server:hasProfile(player) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local receipts = DAT_Server:get(player, 'Receipts') or {}

	if receipts[Info.PurchaseId] then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	local ok, err = pcall(grant, player, config)

	if not ok then
		warn('Store grant failed', Info.PurchaseId, err)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	DAT_Server:set(player, {'Receipts', Info.PurchaseId}, os.time(), true)
	trimReceipts(player)
	ANL_SSignals.Track:Fire(player, 'PurchaseDone', Info.CurrencySpent or 1, config.Id)

	pcall(function()
		DAT_Server:getProfile(player):Save()
	end)

	return Enum.ProductPurchaseDecision.PurchaseGranted
end

local function loadPlayer(Player: Player)
	DAT_Server:waitForData(Player)

	if Player.Parent ~= PLS then
		return
	end

	for id, owned in DAT_Server:get(Player, 'Passes') or {} do
		if owned == true then
			unlockPass(Player, id, false)
		end
	end

	local store = DAT_Server:get(Player, 'Store') or {}

	for _, config in STR_CONFIGS.Products do
		if config.Once and store[config.Id] == true then
			Player:SetAttribute('Bought'..config.Id, true)
		end
	end

	-- when the starter pack popup was last shown, so it shows at most once a day
	Player:SetAttribute('StarterOfferAt', if typeof(store.StarterOfferAt) == 'number' then store.StarterOfferAt else 0)

	if typeof(store.BoostUntil) == 'number' and store.BoostUntil > os.time() then
		Player:SetAttribute('BoostUntil', store.BoostUntil)

		task.delay(store.BoostUntil - os.time() + 1, function()
			if Player.Parent == PLS then
				refreshMultiplier(Player)
			end
		end)
	end

	refreshMultiplier(Player)

	for passId, config in passes do
		if Player:GetAttribute('Pass'..config.Id) ~= true then
			local ok, owns = pcall(MPS.UserOwnsGamePassAsync, MPS, Player.UserId, passId)

			if ok and owns then
				unlockPass(Player, config.Id, true)
			end
		end
	end
end

function StoreServiceServer:AddBoost(Player: Player, Minutes: number)
	addBoost(Player, Minutes)
end

function StoreServiceServer:Init()
	for _, config in STR_CONFIGS.Passes do
		if config.PassId > 0 then
			passes[config.PassId] = config
		end
	end

	for _, config in STR_CONFIGS.Products do
		if config.ProductId > 0 then
			products[config.ProductId] = config
		end
	end

	MPS.ProcessReceipt = processReceipt

	MPS.PromptGamePassPurchaseFinished:Connect(function(Player, PassId, Purchased)
		local config = passes[PassId]

		if Purchased and config then
			unlockPass(Player, config.Id, true)
			celebrate(Player, 'PASS UNLOCKED!', config.Name)
			ANL_SSignals.Track:Fire(Player, 'PurchaseDone', 1, config.Id)
		end
	end)

	RPS.Remotes.StoreService.StarterShown.OnServerEvent:Connect(function(Player)
		local last = Player:GetAttribute('StarterOfferAt')

		-- only the first call in a gap counts, so spamming it does nothing
		if not DAT_Server:hasProfile(Player) or (typeof(last) == 'number' and os.time() - last < STR_CONFIGS.StarterOfferGap) then
			return
		end

		Player:SetAttribute('StarterOfferAt', os.time())
		DAT_Server:set(Player, {'Store', 'StarterOfferAt'}, os.time(), true)
	end)

	local function added(Player: Player)
		Player:GetAttributeChangedSignal('GroupMember'):Connect(function()
			refreshMultiplier(Player)
		end)

		Player.CharacterAdded:Connect(function(Character)
			if Player:GetAttribute('PassVIP') == true then
				tagVip(Character)
			end
		end)

		loadPlayer(Player)
	end

	PLS.PlayerAdded:Connect(added)

	for _, player in PLS:GetPlayers() do
		task.spawn(added, player)
	end
end

return StoreServiceServer
