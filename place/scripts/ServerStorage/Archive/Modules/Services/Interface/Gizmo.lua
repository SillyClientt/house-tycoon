--!strict
local Gizmo = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local WKS = game:GetService('Workspace')
local PPS = game:GetService('ProximityPromptService')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local RWD_UTILS = require(RPS.Modules.Services.RewardService.RewardUtils)
local TOL_CONFIGS = require(RPS.Modules.Services.ToolService.ToolConfigs)
local INT_UTILS = require(RPS.Modules.Services.InterfaceService.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local gizmo = gui:WaitForChild('Gizmo')
local gill = gizmo:WaitForChild('Gill')
local store = gizmo:WaitForChild('Store')
local bubble = gizmo:WaitForChild('Bubble')
local scroller = store:WaitForChild('Scroller')
local itemTemplate = scroller:WaitForChild('Item')

local initPos = {
	Gill = gill.Position,
	Store = store.Position,
	Bubble = bubble.Position
}

local hiddenPos = {
	Gill = UDim2.fromScale(-.2, .6),
	Store = UDim2.fromScale(1.2, .85),
	Bubble = UDim2.fromScale(.2, -.1)
}

local tweens: {[Instance]: Tween} = {}

local toggle = false
local newStock = false
local lastSound: Sound?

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

-- restock gizmo's store stock
local function restock(StockData: any?)
	local stockData = DAT_Client:get('GizmoStock')
	local newStock = StockData or stockData.Stock
	
	local zappedFish = DAT_Client:get('ZappedFish')

	for itemName, config in TOL_CONFIGS.Gizmo do
		local data = newStock[itemName]
		local found = scroller:FindFirstChild(itemName) :: typeof(itemTemplate)?
		local item = found or itemTemplate:Clone()
		local left = data and data.AmountLeft > 0 and data.AmountLeft
		
		item.Name = itemName
		item.Icon.Image = config.Image
		item.Left.Amount.Text = left and data.AmountLeft..' LEFT' or 'NO STOCK'
		item.Left.ImageColor3 = left and Color3.new(1,1,1) or Color3.new(.3,.3,.3)
		item.Buy.Cost.Text = RWD_UTILS.ToString(config.Cost)
		item.Description.Text = config.Description
		item.Title.Text = itemName
		item.ImageColor3 = left and Color3.new(1,1,1) or Color3.new(.6,.6,.6)
		item.InfoFrame.Description.Text = config.Info
		item.LayoutOrder = config.Cost
		item.ZIndex = config.Cost

		if zappedFish == 0 then
			if itemName:match('Battery') then
				item.Title.Text = '???'
				item.Description.Text = '???'
				item.InfoFrame.Description.Text = '???'
			end
		end

		item.Visible = true
		item.Parent = scroller

		if not found then
			item.Buy.MouseButton1Click:Connect(function()
				RPS.Remotes.ToolService.BuyGadget:FireServer(itemName)
			end)

			addButtonEffect(item.Buy, {BackgroundTransparency = 0.7}, {BackgroundTransparency = 1})

			item.Info.MouseButton1Click:Connect(function()
				item.InfoFrame.Visible = true
			end)

			item.Info.MouseLeave:Connect(function()
				item.InfoFrame.Visible = false
			end)
		end
	end
end

-- toggle store
local function toggleStore(Toggle: boolean)
	local old = toggle
	
	if not gizmo.Visible then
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

	if tweens[gill] then
		tweens[gill]:Destroy()
	end

	if tweens[bubble] then
		tweens[bubble]:Destroy()
	end

	if tweens[store] then
		tweens[store]:Destroy()
	end
	
	if toggle and not gizmo.Visible then
		gill.Position = hiddenPos.Gill
		bubble.Position = hiddenPos.Bubble
		store.Position = initPos.Store
		
		gizmo.Visible = true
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

	local finalGillPos = toggle and initPos.Gill or hiddenPos.Gill
	local finalBubblePos = toggle and initPos.Bubble or hiddenPos.Bubble
	local finalStorePos = toggle and initPos.Store or hiddenPos.Store

	INT_UTILS.TweenGuiObject(gill, TweenInfo.new(.25, Enum.EasingStyle.Cubic), {Position = finalGillPos})
	INT_UTILS.TweenGuiObject(bubble, TweenInfo.new(.25, Enum.EasingStyle.Cubic), {Position = finalBubblePos})
	INT_UTILS.TweenGuiObject(store, TweenInfo.new(.25, Enum.EasingStyle.Cubic), {Position = finalStorePos})
end

-- initialize gizmo ui
function Gizmo:Init()
	PPS.PromptTriggered:Connect(function(Prompt, Player)
		if Prompt:HasTag('GizmoPrompt') and Player == plr then
			toggleStore(true)

			Prompt.PromptHidden:Once(function()
				if lastSound then
					lastSound:Stop()
				end
				toggleStore(false)
			end)
		end
	end)
	
	restock()
	RPS.Remotes.ToolService.UpdateGizmoStock.OnClientEvent:Connect(restock)
	DAT_Client:getChangedSignal('GizmoStock'):Connect(function()
		restock()
	end)

	RPS.Remotes.ToolService.UpdateGizmoTimer.OnClientEvent:Connect(function(Timer: number)
		store.Timer.Text = RWD_UTILS.ToTimer2(math.max(Timer, 0))
	end)
	
	addButtonEffect(store.Close)
	
	store.Close.Activated:Connect(function()
		toggleStore(false)
	end)
end

return Gizmo
