--!strict
local StoreServiceClient = {}

local PLS = game:GetService('Players')
local MPS = game:GetService('MarketplaceService')
local RPS = game:GetService('ReplicatedStorage')

local STR_CONFIGS = require(RPS.Modules.Configs.StoreConfigs)
local TUT_CONFIGS = require(RPS.Modules.Configs.TutorialConfigs)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local ICN_CONFIGS = require(RPS.Modules.Configs.IconConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)

local plr = PLS.LocalPlayer :: Player

local window: Frame
local grid: ScrollingFrame
local cardTemplate: Frame
local tabs: {[string]: TextButton} = {}
local prices: {[string]: string} = {}
local current = 'Passes'
local ROBUX = utf8.char(0xE002)

local function getPrice(Id: number, Kind: Enum.InfoType): string
	local key = tostring(Kind)..Id

	if prices[key] then
		return prices[key]
	end

	if Id <= 0 then
		return 'SOON'
	end

	local ok, info = pcall(MPS.GetProductInfo, MPS, Id, Kind)
	prices[key] = if ok and info.PriceInRobux then ROBUX..' '..INT_UTILS.FormatNumber(info.PriceInRobux) else '...'

	return prices[key]
end

function StoreServiceClient:PromptPass(Id: string)
	for _, config in STR_CONFIGS.Passes do
		if config.Id == Id then
			if config.PassId > 0 then
				MPS:PromptGamePassPurchase(plr, config.PassId)
				RPS.Remotes.AnalyticsService.Track:FireServer('PurchasePrompted')
			else
				INT_CSignals.Notify:Fire('THIS PASS IS COMING SOON!', Color3.fromRGB(255, 200, 80), 'Error')
			end

			return
		end
	end
end

local function buy(Config: {[string]: any}, IsPass: boolean)
	if IsPass then
		StoreServiceClient:PromptPass(Config.Id)
	elseif Config.ProductId > 0 then
		MPS:PromptProductPurchase(plr, Config.ProductId)
		RPS.Remotes.AnalyticsService.Track:FireServer('PurchasePrompted')
	else
		INT_CSignals.Notify:Fire('COMING SOON!', Color3.fromRGB(255, 200, 80), 'Error')
	end
end

local function card(Config: {[string]: any}, IsPass: boolean, Order: number)
	local owned = IsPass and plr:GetAttribute('Pass'..Config.Id) == true or (Config.Once and plr:GetAttribute('Bought'..Config.Id) == true)
	local tile = cardTemplate:Clone()
	local banner = tile:WaitForChild('Banner') :: Frame
	local icon = banner:WaitForChild('Art') :: ImageLabel
	local button = tile:WaitForChild('Buy') :: TextButton
	local price = if owned then 'OWNED' elseif IsPass then getPrice(Config.PassId, Enum.InfoType.GamePass) else getPrice(Config.ProductId, Enum.InfoType.Product)

	tile.Name = Config.Id
	tile.LayoutOrder = Order
	tile.Visible = true
	INT_UTILS.Skin(banner, THEME.Colors[Config.Color] or THEME.Colors.Violet, 16, 12)
	icon.Image = ICN_CONFIGS[Config.Icon] or ''
	icon.Rotation = math.random(-8, 8);
	(tile:WaitForChild('Title') :: TextLabel).Text = Config.Name;
	(tile:WaitForChild('Text') :: TextLabel).Text = Config.Text
	INT_UTILS.Skin(button, if owned then THEME.Colors.Plum else THEME.Colors.Leaf, 14, 9);
	(button:WaitForChild('Label') :: TextLabel).Text = price
	tile.Parent = grid

	if not owned then
		INT_UTILS.Bounce(button)

		button.Activated:Connect(function()
			buy(Config, IsPass)
		end)
	end
end

local function render()
	for _, child in grid:GetChildren() do
		if child:IsA('Frame') and child ~= cardTemplate then
			child:Destroy()
		end
	end

	for id, tab in tabs do
		INT_UTILS.SetPicked(tab, id == current)
	end

	if current == 'Passes' then
		for index, config in STR_CONFIGS.Passes do
			card(config, true, index)
		end
	else
		for index, config in STR_CONFIGS.Products do
			if config.Tab == current then
				card(config, false, index)
			end
		end
	end
end

local function open(Tab: string?)
	current = Tab or current
	INT_UTILS.Open(window)
	task.spawn(render)
end

local BUSY_PANELS = {'Catalogue', 'Jobs', 'Controls', 'BoardExit'}
local BUSY_WINDOWS = {'Career', 'Daily', 'Gifts', 'Settings', 'Streets', 'HouseDone'}

-- true while the player is shopping, building, reading a board, in a window or still in the tutorial
local function isBusy(): boolean
	local plrGui = plr:FindFirstChild('PlayerGui')
	local hud = plrGui and plrGui:FindFirstChild('HUD')
	local step = plr:GetAttribute('TutorialStep')

	if typeof(step) == 'number' and step ~= TUT_CONFIGS.Done then
		return true
	end

	for _, name in BUSY_PANELS do
		local panel = hud and hud:FindFirstChild(name) :: GuiObject?

		if panel and panel.Visible then
			return true
		end
	end

	for _, name in BUSY_WINDOWS do
		local gui = plrGui and plrGui:FindFirstChild(name)
		local other = gui and gui:FindFirstChild('Window') :: GuiObject?

		if other and other.Visible then
			return true
		end
	end

	return false
end

local function starterOffer()
	if plr:GetAttribute('BoughtStarter') == true then
		return
	end

	-- never pop up on top of something the player is doing; wait until they are free
	-- (free for two checks in a row, so it does not jump in the moment a window closes)
	local freeChecks = 0

	while freeChecks < 2 do
		task.wait(2)
		freeChecks = if isBusy() then 0 else freeChecks + 1
	end

	if window.Visible then
		return
	end

	-- shown already today (in this or an earlier visit): don't show it again
	local last = plr:GetAttribute('StarterOfferAt')

	if typeof(last) ~= 'number' or os.time() - last < STR_CONFIGS.StarterOfferGap then
		return
	end

	RPS.Remotes.StoreService.StarterShown:FireServer()

	for _, config in STR_CONFIGS.Products do
		if config.Id == 'Starter' and config.ProductId > 0 then
			open('Packs')
		end
	end
end

function StoreServiceClient:Open(Tab: string?)
	open(Tab)
end

function StoreServiceClient:Init()
	local gui = plr:WaitForChild('PlayerGui'):WaitForChild('Store')
	local button = INT_UTILS.GetSideButton('Store')

	window = gui:WaitForChild('Window') :: Frame

	local body = INT_UTILS.HookWindow(window)
	local bar = body:WaitForChild('Tabs')

	grid = body:WaitForChild('Grid') :: ScrollingFrame
	cardTemplate = grid:WaitForChild('Card') :: Frame

	for _, tab in STR_CONFIGS.Tabs do
		local tabButton = bar:WaitForChild(tab.Id) :: TextButton

		INT_UTILS.Bounce(tabButton)
		tabs[tab.Id] = tabButton

		tabButton.Activated:Connect(function()
			current = tab.Id
			render()
		end)
	end

	button.Activated:Connect(function()
		if window.Visible then
			window.Visible = false
		else
			open()
		end
	end)

	plr.AttributeChanged:Connect(function(Name)
		if window.Visible and (string.sub(Name, 1, 4) == 'Pass' or string.sub(Name, 1, 6) == 'Bought') then
			render()
		end
	end)

	task.delay(STR_CONFIGS.StarterOffer, starterOffer)
end

return StoreServiceClient
