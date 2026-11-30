--!strict
local Velvet = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local WKS = game:GetService('Workspace')
local PPS = game:GetService('ProximityPromptService')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local RWD_UTILS = require(RPS.Modules.Services.RewardService.RewardUtils)
local TOL_CONFIGS = require(RPS.Modules.Services.ToolService.ToolConfigs)
local STR_CONFIGS = require(RPS.Modules.Services.StoreService.StoreConfigs)
local IMG_CONFIGS = require(RPS.Modules.Services.ImageService.ImageConfigs)
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)

local plr = PLS.LocalPlayer :: Player
local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local velvet = gui:WaitForChild('Velvet')
local store = velvet:WaitForChild('Store')
local collection = velvet:WaitForChild('Collection')
local closeB = velvet:WaitForChild('Close')
local currencies = velvet:WaitForChild('Currencies')
local scroller = collection:WaitForChild('Scroller')
local itemTemplate = scroller:WaitForChild('Item')

local tweens: {[Instance]: Tween} = {}

local orders: {Tool: {[string]: number}, Skin: {[string]: number}} = {
	Tool = {
		Sponge = 0,
		Scraper = 10,
		Toothbrush = 20,
		Helmet = 30,
		Station = 40
	},
	
	Skin = {
		Kelp = 0,
		Coral = 100,
		Toxic = 200,
		Gold = 300,
		Pearl = 400,
		Daily = 500
	}
}

local toggle = false
local newStock = false
local lastSound: Sound?
local selected: typeof(itemTemplate)?

-- rotate button on hover
local function addButtonEffect(Button: GuiButton, Hover: {[string]: any}?, Leave: {[string]: any}?)
	local size = Button.Size

	Button.MouseEnter:Connect(function()
		if tweens[Button] then
			tweens[Button]:Destroy()
		end

		local tween = TWS:Create(Button, TweenInfo.new(.15, Enum.EasingStyle.Cubic), Hover or {
			Rotation = 5,
			Size = UDim2.fromScale(size.X.Scale * 1.1,size.Y.Scale * 1.1)
		})
		tweens[Button] = tween
		tween:Play()
	end)
	Button.MouseLeave:Connect(function()
		if tweens[Button] then
			tweens[Button]:Destroy()
		end

		local tween = TWS:Create(Button, TweenInfo.new(.1, Enum.EasingStyle.Cubic), Leave or {
			Rotation = 0,
			Size = size
		})
		tweens[Button] = tween
		tween:Play()
	end)
end

-- select skin item button
local function selectItem(ItemButton: typeof(itemTemplate)?)
	if not ItemButton and selected then
		selected.Equip.Visible = false
		selected.Unequip.Visible = false
		return
	end
	
	if ItemButton then
		if ItemButton.Locked.Visible then
			INT_CSignals.Notify:Fire('This item is locked! Buy it to unlock it!')
			return
		end
		
		if selected then
			selected.Equip.Visible = false
			selected.Unequip.Visible = false
		end

		local skinsData = DAT_Client:get('Skins')
		
		local tool = ItemButton:GetAttribute('Tool') :: string
		local skin = ItemButton:GetAttribute('Skin') :: string
		
		if not skinsData[skin] or not skinsData[skin][tool] then
			ItemButton.Equip.Visible = false
			ItemButton.Unequip.Visible = false
			return
		end

		local equippedData = DAT_Client:get('EquippedTools')
		local station = DAT_Client:get('StationSkin')
		local helmet = DAT_Client:get('HelmetSkin')
		
		if tool == 'Helmet' then
			ItemButton.Equip.Visible = helmet ~= skin
			ItemButton.Unequip.Visible = helmet == skin
		elseif tool == 'Station' then
			ItemButton.Equip.Visible = station ~= skin
			ItemButton.Unequip.Visible = station == skin
		else
			local equipped = equippedData[tool]
			
			ItemButton.Equip.Visible = equipped ~= skin
			ItemButton.Unequip.Visible = equipped == skin
		end
		
		selected = ItemButton
	end
end

-- restock velvet's store stock
local function updateStock(StockData: any?)
	local stockData = DAT_Client:get('VelvetStock')
	local newStock = StockData or stockData.Stock

	local skinsData = DAT_Client:get('Skins')
	
	for tool, inStock in newStock do
		local config = STR_CONFIGS.Skins[inStock]
		
		local itemB = store.Items:FindFirstChild(tool) :: typeof(store.Items.Helmet)
		local skinTitle = store.Skins:FindFirstChild(tool) :: TextLabel
		local mutationCost = store.MutationCosts:FindFirstChild(tool) :: typeof(store.MutationCosts.Helmet)
		local shellsCost = store.ShellCosts:FindFirstChild(tool) :: typeof(store.ShellCosts.Helmet)
		local unlocked = skinsData[config.SkinCurrency] and skinsData[config.SkinCurrency][config.Tool] and true or false
		local buyB = itemB.Buy

		itemB.Icon.Image = config.Image
		itemB.Owned.Visible = unlocked
		
		if itemB.Buy.Visible then
			itemB.Buy.Visible = not unlocked
		end
		
		skinTitle.Text = config.DisplayName:upper()
		
		mutationCost.Amount.Text = RWD_UTILS.ToString(config.Cost)
		mutationCost.Icon.Image = IMG_CONFIGS[config.SkinCurrency]
		
		shellsCost.Amount.Text = RWD_UTILS.ToString(config.ShellsCost)
		
		if itemB:GetAttribute('Connected') then
			continue
		end
		
		itemB:SetAttribute('Connected', true)
		
		addButtonEffect(buyB)
		
		buyB.Activated:Connect(function()
			RPS.Remotes.ToolService.BuySkin:FireServer(tool)
		end)
		
		itemB.Activated:Connect(function()
			for _, child in store.Items:GetChildren() :: {typeof(store.Items.Helmet)} do
				child.Buy.Visible = child.Name == itemB.Name and not child.Owned.Visible
			end
		end)
	end
	
	local char = plr.Character or plr.CharacterAdded:Wait()
	
	for toolName, config in STR_CONFIGS.Skins do
		local found = scroller:FindFirstChild(toolName) :: typeof(itemTemplate)?
		local item = found or itemTemplate:Clone()
		local unlocked = skinsData[config.SkinCurrency] and skinsData[config.SkinCurrency][config.Tool] and true or false

		local order = 0
		
		item.Visible = config.Tool ~= 'Toothbrush'
		
		order += orders.Tool[config.Tool] or 0
		order += orders.Skin[config.SkinCurrency] or 0
		
		item.Name = toolName
		item.Icon.Image = config.Image
		item.Title.Text = config.DisplayName:upper()
		
		item.LayoutOrder = order
		
		item.Equipped.Visible = plr.Backpack:FindFirstChild(toolName) and true or char:FindFirstChild(toolName) and true or false
		
		if item.Equipped.Visible then
			item.Locked.Visible = false
		else
			item.Locked.Visible = not unlocked
		end
		
		item.Visible = true
		item.Parent = scroller
			
		if not found then
			item:SetAttribute('Tool', config.Tool)
			item:SetAttribute('Skin', config.SkinCurrency)
			
			addButtonEffect(item)
			
			addButtonEffect(item.Equip)
			addButtonEffect(item.Unequip)
			
			item.Equip.Activated:Connect(function()
				RPS.Remotes.ToolService.EquipSkin:FireServer(config.Tool, config.SkinCurrency)
			end)
			
			item.Unequip.Activated:Connect(function()
				RPS.Remotes.ToolService.UnequipSkin:FireServer(config.Tool)
			end)
			
			item.Activated:Connect(function()
				selectItem(item, config.Tool, config.SkinCurrency)
			end)
		end
	end
	
	selectItem(selected)
end

-- toggle store
local function toggleStore(Toggle: boolean)
	local old = toggle
	
	if not velvet.Visible then
		old = false
	end
	
	if Toggle == nil then
		toggle = not toggle
	else
		toggle = Toggle
	end
	
	if toggle == old then
		return
	end

	if tweens[velvet] then
		tweens[velvet]:Destroy()
	end
	
	if toggle and not velvet.Visible then
		velvet.GroupTransparency = 1
		velvet.Visible = true
	end
	
	if toggle then
		if lastSound then
			lastSound:Stop()
		end
		
		local sound = script.NewStock
		
		if not newStock then
			local greetings = script.Greetings:GetChildren() :: {Sound}
			sound = greetings[math.random(1, #greetings)]
		end
		
		sound:Play()
		lastSound = sound
	end

	local finalTransparency = toggle and 0 or 1
	velvet.Interactable = toggle

	tweens[velvet] = TWS:Create(velvet, TweenInfo.new(.25, Enum.EasingStyle.Cubic), {
		GroupTransparency = finalTransparency
	})
	tweens[velvet]:Play()
end

-- initialize velvet ui
function Velvet:Init()
	PPS.PromptTriggered:Connect(function(Prompt, Player)
		if Prompt:HasTag('VelvetPrompt') and Player == plr then
			toggleStore(true)

			Prompt.PromptHidden:Once(function()
				if lastSound then
					lastSound:Stop()
				end
				toggleStore(false)
			end)
		end
	end)
	
	updateStock()
	RPS.Remotes.ToolService.UpdateVelvetStock.OnClientEvent:Connect(updateStock)
	
	RPS.Remotes.ToolService.UpdateVelvetTimer.OnClientEvent:Connect(function(Timer: number)
		store.Stock.Timer.Text = 'NEW STYLES IN '..RWD_UTILS.ToTimer2(math.max(Timer, 0))
	end)

	addButtonEffect(closeB)

	closeB.Activated:Connect(function()
		if collection.Visible then
			collection.Visible = false
			return
		end
		
		toggleStore(false)
	end)
	
	addButtonEffect(store.ViewCollection)
	
	store.ViewCollection.Activated:Connect(function()
		collection.Visible = not collection.Visible
	end)
	
	for _, buy in store.Buy:GetChildren() :: {ImageButton} do
		addButtonEffect(buy)
		
		buy.Activated:Connect(function()
			RPS.Remotes.ToolService.BuySkin:FireServer(buy.Name)
		end)
	end
	
	DAT_Client:getChangedSignal('VelvetStock'):Connect(function()
		updateStock()
	end)
	DAT_Client:getChangedSignal('MutationCurrencies'):Connect(function(NewCurrencies)
		if typeof(NewCurrencies) == 'number' then
			return
		end
		
		for mutation, amount in NewCurrencies do
			local frame = currencies:FindFirstChild(mutation)

			if frame then
				local label = frame:FindFirstChild('Amount') :: TextLabel
				label.Text = RWD_UTILS.ToString(amount)
			end
		end
	end)
	
	DAT_Client:getChangedSignal('Shells'):Connect(function(NewShells)
		currencies.Shells.Amount.Text = RWD_UTILS.ToString(NewShells)
	end)

	local shells = DAT_Client:get('Shells')
	currencies.Shells.Amount.Text = RWD_UTILS.ToString(shells)
	
	local mutationCurrencies = DAT_Client:get('MutationCurrencies')

	for mutation, amount in mutationCurrencies do
		local frame = currencies:FindFirstChild(mutation)

		if frame then
			local label = frame:FindFirstChild('Amount') :: TextLabel
			label.Text = RWD_UTILS.ToString(amount)
		end
	end
	
	DAT_Client:getChangedSignal('Skins'):Connect(function()
		updateStock()
	end)
	DAT_Client:getChangedSignal('EquippedTools'):Connect(function()
		updateStock()
	end)
	DAT_Client:getChangedSignal('StationSkin'):Connect(function()
		updateStock()
	end)
	DAT_Client:getChangedSignal('HelmetSkin'):Connect(function()
		updateStock()
	end)
end

return Velvet
