--!strict
local Inventory = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local UIS = game:GetService('UserInputService')

--local INV_CONFIGS = require(RPS.Modules.Services.InventoryService.InventoryConfigs)
local DAT_Client = require(RPS.Modules.Packages.DataService).client
local TOL_CONFIGS = require(RPS.Modules.Services.ToolService.ToolConfigs)
local IMG_CONFIGS = require(RPS.Modules.Services.ImageService.ImageConfigs)
local STR_CONFIGS = require(RPS.Modules.Services.StoreService.StoreConfigs)
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local gui = (plrGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local inventory = gui:WaitForChild('Inventory')
local backpackFrame = gui:WaitForChild('Backpack')

type SlotButton = typeof(inventory.Content.Items.Inner['1'])

local itemsTween: Tween
local closed = not inventory.Content.Items.Visible
local selectedSlot: SlotButton?
local equippedSlot: SlotButton?

local itemsAdded = 0

local slots: {[SlotButton]: Tool?} = {}

-- add item added ui display
local function addItem(Item: string, AmountAdded: number)
	local itemAdded = script.ItemAdded
	
	local children = inventory.Additions:GetChildren()
	local scaleY = inventory.Additions.Size.Y.Scale
	
	
	local clone = itemAdded:Clone()
	clone.Description.Text = `+{AmountAdded} {Item}` .. (AmountAdded > 1 and 's' or '')
	clone.Position = UDim2.fromScale(0, 1 - (itemsAdded * (1/scaleY)))
	clone.Parent = inventory.Additions

	inventory.ItemSound:Play()

	itemsAdded += 1
	local added = itemsAdded
	
	task.delay(3, function()
		local tween = TWS:Create(clone, TweenInfo.new(.5, Enum.EasingStyle.Cubic), {Position = UDim2.fromScale(0,1.05), GroupTransparency = 1})
		tween:Play()
		
		tween.Completed:Wait()
		clone:Destroy()
		
		if itemsAdded == added then
			itemsAdded = 0
		end
	end)
end

-- toggle item slot
local function toggleSlot(Slot: SlotButton, Toggle: boolean)
	local tool = slots[Slot]

	if tool then
		if Toggle then
			if equippedSlot then
				local equippedTool = slots[equippedSlot]

				if equippedTool then
					equippedTool.Parent = plr.Backpack
				end
				
				equippedSlot.Item.UIStroke.Enabled = false
				equippedSlot.Scrap.Visible = false
			end

			tool.Parent = plr.Character
			equippedSlot = Slot
			Slot.Item.UIStroke.Enabled = true
			
			Slot.Scrap.Visible = true
		else
			tool.Parent = plr.Backpack
			equippedSlot = nil
			Slot.Item.UIStroke.Enabled = false
			Slot.Scrap.Visible = false
		end
	end
end

-- select item slot
local function selectSlot(Slot: SlotButton?)
	if selectedSlot and Slot ~= selectedSlot then
		selectedSlot.Plus.TextTransparency = 0.8
		selectedSlot.Plus.Size = UDim2.fromScale(.8, .8)
	end
	
	if Slot then
		if Slot == selectedSlot then
			Slot.Plus.TextTransparency = 0.3
			Slot.Plus.Size = UDim2.fromScale(.8, .8)
			selectedSlot = nil
			
			backpackFrame.Visible = false
		else
			Slot.Plus.TextTransparency = 0
			Slot.Plus.Size = UDim2.fromScale(1.1, 1.1)
			selectedSlot = Slot
			
			if Slot.Plus.Visible then
				backpackFrame.Visible = true
			end
		end
		
		toggleSlot(Slot, equippedSlot ~= Slot)
	else
		selectedSlot = nil
	end
end

-- toggle items list
local function toggleItems()
	if itemsTween then
		itemsTween:Destroy()
	end

	if closed then
		closed = false
		inventory.Content.Items.Size = UDim2.fromScale(0, 0)
		inventory.Content.Items.Visible = true

		itemsTween = TWS:Create(inventory.Content.Items, TweenInfo.new(.3, Enum.EasingStyle.Cubic), {Size = UDim2.fromScale(.7,1)})

		if not inventory.InventoryOpen.IsPlaying then
			inventory.InventoryOpen:Play()
		end
	else
		closed = true
		itemsTween = TWS:Create(inventory.Content.Items, TweenInfo.new(.3, Enum.EasingStyle.Cubic), {Size = UDim2.fromScale(0,0)})

		itemsTween.Completed:Once(function()
			inventory.Content.Items.Visible = false
		end)

		selectSlot()
		
		if not inventory.InventoryClose.IsPlaying then
			inventory.InventoryClose:Play()
		end
	end

	itemsTween:Play()
end

-- add to slots
local function addToSlots(Tool: Tool)
	for _, tool in slots do
		if tool == Tool then
			return
		end
	end
	
	local empty: SlotButton? = selectedSlot and not slots[selectedSlot] and selectedSlot or nil
	
	if not empty then
		for i = 1,5 do
			local button = inventory.Content.Items.Inner:FindFirstChild(tostring(i)) :: SlotButton
			local tool = slots[button]

			if not tool and not empty then
				empty = button
				break
			end
		end
	end
	
	local char = plr.Character
	local backpack = plr.Backpack
	local config-- = INV_CONFIGS[Tool.Name]
	
	if not empty then
		return
	end
	
	slots[empty] = Tool
	empty.Item.Visible = true
	empty.Plus.Visible = false
	empty:SetAttribute('Item', Tool.Name)

	local existing = empty.Item:FindFirstChildOfClass('Tool')

	if existing then
		existing:Destroy()
	end
	
	local image = IMG_CONFIGS[Tool.Name] or TOL_CONFIGS.Gizmo[Tool.Name] and TOL_CONFIGS.Gizmo[Tool.Name].Image or  STR_CONFIGS.Skins[Tool.Name] and STR_CONFIGS.Skins[Tool.Name].Image
	
	if image then
		empty.Item.Icon.Image = image
		empty.Item.Icon.Visible = true
	else
		local clone = Tool:Clone()
		clone.Parent = empty.Item
		clone:PivotTo(Tool:GetAttribute('ViewCF') or CFrame.new(0,0,-2.5))
	end
	
	local ancConn: RBXScriptConnection
	local desConn: RBXScriptConnection
	local amountConn

	local inventoryData = DAT_Client:get('Inventory')
	local data = inventoryData[Tool.Name]

	if data and data.Amount > 1 then
		--empty.Item.Stack.Visible = true
		empty.Item.Stack.Text = 'x'..data.Amount
		
		amountConn = DAT_Client:getChangedSignal('Inventory'):Connect(function(NewInventoryData)
			local gadgetData = NewInventoryData[Tool.Name]
			
			if not gadgetData then
				if amountConn then
					amountConn:Disconnect()
				end
				
				return
			end
			
			if gadgetData.Amount <= 1 then
				empty.Item.Stack.Visible = false

				if amountConn then
					amountConn:Disconnect()
				end
			end
			
			empty.Item.Stack.Visible = 'x'..gadgetData.Amount
		end)
	end
	
	local function disconnect()
		ancConn:Disconnect()
		desConn:Disconnect()

		if amountConn then
			amountConn:Disconnect()
		end

		local filled: SlotButton?

		for slotB, tool in slots do
			if tool == Tool then
				filled = slotB
				break
			end
		end

		if filled then
			slots[filled] = nil
			filled:SetAttribute('Item', nil)

			filled.Item.Visible = false
			filled.Item.UIStroke.Enabled = false
			filled.Plus.Visible = true
			filled.Scrap.Visible = false
		end

		if selectedSlot and not slots[selectedSlot] then
			selectSlot()
		end
		
		if equippedSlot == filled then
			equippedSlot = nil
		end
	end

	ancConn = Tool.AncestryChanged:Connect(function(_, Parent)
		if Parent == plr.Character or Parent == plr:FindFirstChildOfClass('Backpack') then
			return
		end
		
		disconnect()
	end)

	desConn = Tool.Destroying:Once(disconnect)
end

-- initialize inventory interface
function Inventory:Init()
	local onboardingTutorial = DAT_Client:get('OnboardingTutorial')
	if onboardingTutorial.Finished or onboardingTutorial.Step >= 2 then
		inventory.Visible = true
	end

	DAT_Client:getChangedSignal('OnboardingTutorial'):Connect(function(NewData)
		if NewData.Finished or NewData.Step >= 2 then
			inventory.Visible = true
		end
	end)
	
	inventory.Content.Actions.Inner.Satchel.Activated:Connect(function()
		toggleItems()
	end)
	
	for _, child in inventory.Content.Actions.Inner:GetChildren() do
		if child:IsA('TextButton') then
			local button = child :: typeof(inventory.Content.Actions.Inner.Satchel)
			
			local sizeTween: Tween
			local txtrTween: Tween
			
			button.MouseEnter:Connect(function()
				if sizeTween then
					sizeTween:Destroy()
				end
				
				if txtrTween then
					txtrTween:Destroy()
				end
				
				sizeTween = TWS:Create(button, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {Size = UDim2.fromScale(.9,.9)})
				txtrTween = TWS:Create(button.Texture, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {ImageColor3 = Color3.fromRGB(255,255,255)})
				
				sizeTween:Play()
				txtrTween:Play()
			end)

			button.MouseLeave:Connect(function()
				if sizeTween then
					sizeTween:Destroy()
				end

				if txtrTween then
					txtrTween:Destroy()
				end

				sizeTween = TWS:Create(button, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {Size = UDim2.fromScale(.8,.8)})
				txtrTween = TWS:Create(button.Texture, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {ImageColor3 = Color3.fromRGB(180,180,180)})

				sizeTween:Play()
				txtrTween:Play()
			end)
		end
	end
	
	for _, slotB: Instance in inventory.Content.Items.Inner:GetChildren() do
		if slotB:IsA('ImageButton') then
			local button = slotB :: SlotButton
			
			button.Activated:Connect(function()
				selectSlot(button)
			end)
			
			button.MouseEnter:Connect(function()
				if selectedSlot ~= button then
					button.Plus.TextTransparency = 0.3
				end
			end)
			
			button.MouseLeave:Connect(function()
				if selectedSlot ~= button then
					button.Plus.TextTransparency = 0.8
				end
			end)
			
			button.Scrap.Activated:Connect(function()
				local tool = slots[button]
				
				if tool and TOL_CONFIGS.Gizmo[tool.Name] then
					RPS.Remotes.ToolService.RemoveGadget:FireServer(tool.Name)
				end
			end)
		end
	end
	
	plr.CharacterAdded:Connect(function()
		for _, slotB in inventory.Content.Items.Inner:GetChildren() do
			if slotB:IsA('ImageButton') then
				local button = slotB :: SlotButton
				
				slots[button] = nil
				button:SetAttribute('Item', nil)
				button.Item.Visible = false
			end
		end
		
		equippedSlot = nil
	end)
	
	local char = plr.Character or plr.CharacterAdded:Wait()
	
	plr.Backpack.ChildAdded:Connect(function(Child)
		if not Child:IsA('Tool') then
			return
		end
		
		addToSlots(Child)
	end)

	plr.CharacterAdded:Connect(function()
		local backpack = plr.Backpack
		backpack.ChildAdded:Connect(function(Child)
			if not Child:IsA('Tool') then
				return
			end

			addToSlots(Child)
		end)

		for _, child in backpack:GetChildren() do
			if not child:IsA('Tool') then
				continue
			end

			addToSlots(child)
		end
	end)
	
	for _, child in plr.Backpack:GetChildren() do
		if not child:IsA('Tool') then
			continue
		end
		
		addToSlots(child)
	end
	
	UIS.InputBegan:Connect(function(Input, Processed)
		if Processed then
			return
		end
		
		if Input.KeyCode == Enum.KeyCode.One then
			local slot = inventory.Content.Items.Inner['1'] :: ImageButton
			toggleSlot(slot :: SlotButton, equippedSlot ~= slot)
		elseif Input.KeyCode == Enum.KeyCode.Two then
			local slot = inventory.Content.Items.Inner['2'] :: ImageButton
			toggleSlot(slot :: SlotButton, equippedSlot ~= slot)
		elseif Input.KeyCode == Enum.KeyCode.Three then
			local slot = inventory.Content.Items.Inner['3'] :: ImageButton
			toggleSlot(slot :: SlotButton, equippedSlot ~= slot)
		elseif Input.KeyCode == Enum.KeyCode.Four then
			local slot = inventory.Content.Items.Inner['4'] :: ImageButton
			toggleSlot(slot :: SlotButton, equippedSlot ~= slot)
		elseif Input.KeyCode == Enum.KeyCode.Five then
			local slot = inventory.Content.Items.Inner['5'] :: ImageButton
			toggleSlot(slot :: SlotButton, equippedSlot ~= slot)
		end
	end)
	
	for _, itemSlot in backpackFrame.Items:GetChildren() do
		if not itemSlot:IsA('Frame') then
			continue
		end
		
		local button = itemSlot:FindFirstChild('Button') :: TextButton
		
		button.Activated:Connect(function()
			local item = itemSlot:GetAttribute('Item')
			
			local filled: SlotButton?
			local filledTool: Tool?
			for slotB, tool in slots do
				if tool and tool.Name == item then
					filled = slotB
					filledTool = tool
					break
				end
			end
			
			if filled == selectedSlot then
				return
			end
			
			if selectedSlot == nil then 
				return
			end
			
			local slotTool = slots[selectedSlot]
			
			if filled then
				if filled and filledTool then
					if filledTool.Name:match('Sponge') or filledTool.Name:match('Scraper') then
						return
					end
				end
				
				filled.Item.Visible = slotTool and true or false
				filled.Item.Icon.Visible = true
				filled.Plus.Visible = not slotTool
				filled:SetAttribute('Item', slotTool and slotTool.Name)

				selectedSlot.Item.Visible = true
				selectedSlot.Item.Icon.Visible = true
				selectedSlot.Plus.Visible = false
				selectedSlot:SetAttribute('Item', item)
				
				selectedSlot.Item.Icon.Image = TOL_CONFIGS.Gizmo[item].Image
				
				if slotTool then
					filled.Item.Icon.Image = TOL_CONFIGS.Gizmo[slotTool.Name].Image
				end
				
				slots[selectedSlot] = slots[filled]
				slots[filled] = slotTool
				
				return
			end

			if slotTool and TOL_CONFIGS.Gizmo[slotTool.Name] and slotTool.Name ~= item then			
				slots[selectedSlot] = nil
				selectedSlot.Item.Visible = false
				selectedSlot.Plus.Visible = true
				selectedSlot:SetAttribute('Item', nil)
				
				RPS.Remotes.ToolService.RemoveGadget:FireServer(slotTool.Name)
			end
			
			if item then
				RPS.Remotes.ToolService.MoveGadget:FireServer(item)
			end
		end)
	end
	
	backpackFrame:GetPropertyChangedSignal('Visible'):Connect(function()
		if not backpackFrame.Visible then
			selectSlot()
		end
	end)
end


return Inventory
