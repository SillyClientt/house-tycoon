--!strict
local Catalogue = {}

--// Services
local PLS = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local RPS = game:GetService('ReplicatedStorage')
local TXS = game:GetService('TextService')

--// Modules
local FRN_CSignals = require(RPS.Modules.Services.FurnitureService.FurnitureClientSignals)
local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local BLD_Client = require(RPS.Modules.Services.BuildService.BuildServiceClient)
local STR_Client = require(RPS.Modules.Services.StoreService.StoreServiceClient)
local FRN_CONFIGS = require(RPS.Modules.Configs.FurnitureConfigs)
local STL_CONFIGS = require(RPS.Modules.Configs.StyleConfigs)
local JOB_UTILS = require(RPS.Modules.Utils.JobUtils)
local FRN_UTILS = require(RPS.Modules.Utils.FurnitureUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local PRO_UTILS = require(RPS.Modules.Utils.ProfessionUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local catalogue = hud:WaitForChild('Catalogue') :: Frame
local closeBtn = catalogue:WaitForChild('Close') :: TextButton
local tabs = catalogue:WaitForChild('Tabs')
local tabTemplate = tabs:WaitForChild('Template') :: TextButton
local items = catalogue:WaitForChild('Items') :: ScrollingFrame
local itemTemplate = items:WaitForChild('Template') :: TextButton
local empty = catalogue:WaitForChild('Empty') :: TextLabel
local filters = catalogue:WaitForChild('Filters')
local searchBox = filters:WaitForChild('Search'):WaitForChild('Box') :: TextBox
local prices = filters:WaitForChild('Prices')
local priceTemplate = prices:WaitForChild('Template') :: TextButton
local sortBtn = filters:WaitForChild('Sort') :: TextButton
local sortLabel = sortBtn:WaitForChild('Label') :: TextLabel
local paintBtn = filters:WaitForChild('Paint') :: TextButton

local EMPTY_JOBS = empty.Text
local EMPTY_BOARD = 'NO JOBS YET! READ YOUR JOB BOARD AND PICK A CLIENT!'
local EMPTY_SEARCH = 'NOTHING FOUND! TRY ANOTHER WORD OR PRICE!'

local currentCategory = FRN_CONFIGS.Categories[1].Id
local currentPrice = FRN_CONFIGS.PriceFilters[1]
local currentSort = 1

local function sizeChip(Chip: TextButton, Text: string, Row: GuiObject)
	local label = Chip:WaitForChild('Label') :: TextLabel
	local size = TXS:GetTextSize(Text, 16, label.Font, Vector2.new(400, 40))
	local row = INT_UTILS.GetRefSize(Row)

	Chip.Size = UDim2.fromScale(math.max(size.X + 22, 48) / row.X, 40 / row.Y)
end

local function setOpen(Open: boolean)
	catalogue.Visible = Open

	if Open then
		INT_UTILS.Pop(catalogue)
		task.defer(INT_UTILS.SelectFirst, catalogue)
	else
		INT_UTILS.ClearSelection(catalogue)
	end
end

local function showModel(Viewport: ViewportFrame, Id: string)
	local asset = FRN_UTILS.GetAsset(Id)

	if not asset then
		return
	end

	local model = asset:Clone()
	model.Parent = Viewport

	local cf, size = model:GetBoundingBox()
	local camera = Instance.new('Camera')
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(cf.Position + Vector3.new(1, 0.9, 1).Unit * size.Magnitude * 1.3, cf.Position)
	camera.Parent = Viewport

	Viewport.CurrentCamera = camera
end

local function matches(Id: string, Search: string): boolean
	local config = FRN_CONFIGS.Items[Id]
	local style = config.Style and STL_CONFIGS.Styles[config.Style]
	local words = string.lower(config.Name..' '..Id..' '..config.Category..' '..(if style then style.Name else ''))

	return string.find(words, Search, 1, true) ~= nil
end

local function sortIds(Ids: {string})
	local sort = FRN_CONFIGS.Sorts[currentSort].Id

	if sort == 'Default' then
		return
	end

	table.sort(Ids, function(A, B)
		local a, b = FRN_CONFIGS.Items[A], FRN_CONFIGS.Items[B]

		if sort == 'Cheapest' and a.Cost ~= b.Cost then
			return a.Cost < b.Cost
		elseif sort == 'Priciest' and a.Cost ~= b.Cost then
			return a.Cost > b.Cost
		end

		return a.Name < b.Name
	end)
end

local function getIds(Category: string, Search: string): {string}
	local ids = {}

	if Search ~= '' then
		for id, config in FRN_CONFIGS.Items do
			if not config.Hidden and matches(id, Search) then
				table.insert(ids, id)
			end
		end

		table.sort(ids, function(A, B)
			return FRN_CONFIGS.Items[A].Name < FRN_CONFIGS.Items[B].Name
		end)
	elseif Category == 'Job' then
		for _, lot in PLT_Client:GetLots() do
			for _, id in JOB_UTILS.GetNeededItems(lot) do
				if FRN_CONFIGS.Items[id] and not table.find(ids, id) then
					table.insert(ids, id)
				end
			end
		end
	else
		for id, config in FRN_CONFIGS.Items do
			if config.Category == Category and not config.Hidden then
				table.insert(ids, id)
			end
		end

		table.sort(ids, function(A, B)
			local a, b = FRN_CONFIGS.Items[A], FRN_CONFIGS.Items[B]
			local lockA, lockB = PRO_UTILS.GetLock(plr, A) ~= nil, PRO_UTILS.GetLock(plr, B) ~= nil

			if lockA ~= lockB then
				return lockB
			end

			if a.Order ~= b.Order then
				return a.Order < b.Order
			end

			return a.Name < b.Name
		end)
	end

	local filtered = {}

	for _, id in ids do
		local cost = FRN_CONFIGS.Items[id].Cost

		if cost >= currentPrice.Min and cost <= currentPrice.Max then
			table.insert(filtered, id)
		end
	end

	sortIds(filtered)

	return filtered
end

local function showCategory(Category: string)
	local search = string.lower((string.gsub(searchBox.Text, '^%s*(.-)%s*$', '%1')))

	currentCategory = Category

	for _, tab in tabs:GetChildren() do
		if tab:IsA('TextButton') and tab ~= tabTemplate then
			INT_UTILS.SetPicked(tab, search == '' and tab.Name == Category)
		end
	end

	for _, chip in prices:GetChildren() do
		if chip:IsA('TextButton') and chip ~= priceTemplate then
			INT_UTILS.SetPicked(chip, chip.Name == currentPrice.Id)
		end
	end

	sortLabel.Text = FRN_CONFIGS.Sorts[currentSort].Name

	for _, child in items:GetChildren() do
		if child:IsA('TextButton') and child ~= itemTemplate then
			child:Destroy()
		end
	end

	local ids = getIds(Category, search)

	empty.Text = if Category ~= 'Job' or search ~= '' or currentPrice.Id ~= 'All' then EMPTY_SEARCH elseif PLT_Client:GetPlot() then EMPTY_BOARD else EMPTY_JOBS
	empty.Visible = #ids == 0

	for index, id in ids do
		local config = FRN_CONFIGS.Items[id]
		local style = config.Style and STL_CONFIGS.Styles[config.Style]
		local button = itemTemplate:Clone()
		local viewport = button:WaitForChild('Viewport') :: ViewportFrame
		local itemName = button:WaitForChild('ItemName') :: TextLabel
		local price = button:WaitForChild('Price') :: TextLabel
		local tag = button:WaitForChild('Tag') :: TextLabel

		button.Name = id
		button.LayoutOrder = index
		button.Visible = true
		itemName.Text = string.upper(config.Name)
		price.Text = INT_UTILS.FormatNumber(config.Cost)..' DH'
		tag.Visible = style ~= nil

		if style then
			tag.Text = string.upper(style.Name)
			tag.BackgroundColor3 = style.Colors[1]
		end

		local lock = PRO_UTILS.GetLock(plr, id)

		if lock then
			tag.Visible = true
			tag.Text = 'LOCKED: '..lock
			tag.BackgroundColor3 = Color3.fromRGB(90, 85, 110)
			viewport.ImageTransparency = 0.55
			price.TextTransparency = 0.5
			local card = INT_UTILS.GetRefSize(button)

			INT_UTILS.Icon(button, 'Lock', UDim2.fromScale(46 / card.X, 46 / card.Y), UDim2.fromScale(0.5 - 23 / card.X, 30 / card.Y), -8)
		end

		button.Parent = items

		showModel(viewport, id)
		INT_UTILS.Bounce(button)

		button.Activated:Connect(function()
			if lock then
				if config.Pass and plr:GetAttribute('Pass'..config.Pass) ~= true then
					STR_Client:PromptPass(config.Pass)
				else
					INT_CSignals.Notify:Fire('LOCKED! '..lock, Color3.fromRGB(255, 90, 90), 'Error')
				end

				return
			end

			setOpen(false)
			FRN_CSignals.ItemSelected:Fire(id)
		end)
	end
end

function Catalogue:Init()
	UIS.InputBegan:Connect(function(Input)
		if Input.KeyCode == Enum.KeyCode.ButtonB and catalogue.Visible then
			setOpen(false)
		end
	end)

	tabTemplate.Visible = false
	itemTemplate.Visible = false
	catalogue.Visible = false

	for index, category in FRN_CONFIGS.Categories do
		local tab = tabTemplate:Clone()
		local tabLabel = tab:WaitForChild('Label') :: TextLabel

		tab.Name = category.Id
		tabLabel.Text = category.Name
		tab.LayoutOrder = index
		tab.Visible = true
		tab.Parent = tabs

		INT_UTILS.Bounce(tab)

		tab.Activated:Connect(function()
			searchBox.Text = ''
			showCategory(category.Id)
		end)
	end

	priceTemplate.Visible = false

	for index, filter in FRN_CONFIGS.PriceFilters do
		local chip = priceTemplate:Clone()
		local chipLabel = chip:WaitForChild('Label') :: TextLabel

		chip.Name = filter.Id
		chipLabel.Text = filter.Name
		sizeChip(chip, filter.Name, prices)
		chip.LayoutOrder = index
		chip.Visible = true
		chip.Parent = prices

		INT_UTILS.Bounce(chip)

		chip.Activated:Connect(function()
			currentPrice = filter
			showCategory(currentCategory)
		end)
	end

	INT_UTILS.Bounce(sortBtn)

	sortBtn.Activated:Connect(function()
		currentSort = currentSort % #FRN_CONFIGS.Sorts + 1
		showCategory(currentCategory)
	end)

	INT_UTILS.Bounce(paintBtn)

	paintBtn.Activated:Connect(function()
		setOpen(false)
		BLD_CSignals.ToolSelected:Fire('Colour')
	end)

	searchBox:GetPropertyChangedSignal('Text'):Connect(function()
		showCategory(currentCategory)
	end)

	INT_UTILS.Bounce(closeBtn)

	closeBtn.Activated:Connect(function()
		setOpen(false)
	end)

	FRN_CSignals.CatalogueToggled:Connect(function()
		if not catalogue.Visible and BLD_Client:GetMode() ~= 'None' then
			BLD_Client:SetMode('None')
		end

		setOpen(not catalogue.Visible)

		if catalogue.Visible then
			showCategory(currentCategory)
		end
	end)

	BLD_CSignals.ModeChanged:Connect(function(Mode)
		if Mode ~= 'None' then
			setOpen(false)
		end
	end)

	INT_CSignals.JobsToggled:Connect(function()
		setOpen(false)
	end)

	plr.AttributeChanged:Connect(function()
		if catalogue.Visible then
			showCategory(currentCategory)
		end
	end)

	RPS:GetAttributeChangedSignal('Seasons'):Connect(function()
		if catalogue.Visible then
			showCategory(currentCategory)
		end
	end)

	showCategory(currentCategory)
end

return Catalogue
