--!strict
local Order = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local TWS = game:GetService('TweenService')
local WKS = game:GetService('Workspace')
local GRP = game:GetService('GroupService')
local PPS = game:GetService('ProximityPromptService')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)
local ORD_CONFIGS = require(RPS.Modules.Services.OrdersService.OrderConfigs)
local RWD_UTILS = require(RPS.Modules.Services.RewardService.RewardUtils)

local plr = PLS.LocalPlayer :: Player
local gui = (plr.PlayerGui:WaitForChild('HUD', 100) :: typeof(game:GetService('StarterGui').HUD))
local order = gui:WaitForChild('Order')
local close = order:WaitForChild('Close')

local tweens: {[Instance]: Tween} = {}

-- rotate button on hover
local function addButtonEffect(Button: ImageButton)
	local size = Button.Size

	Button.MouseEnter:Connect(function()
		if tweens[Button] then
			tweens[Button]:Destroy()
		end

		local tween = TWS:Create(Button, TweenInfo.new(.15, Enum.EasingStyle.Cubic), {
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

		local tween = TWS:Create(Button, TweenInfo.new(.1, Enum.EasingStyle.Cubic), {
			Rotation = 0,
			Size = size
		})
		tweens[Button] = tween
		tween:Play()
	end)
end

-- update orders frames
local function updateOrders()
	local ordersData = DAT_Client:get('Orders')
	
	for _, child in order.Orders:GetChildren() :: {typeof(order.Orders.Basic)} do
		local orderData = ordersData[child.Name]
		
		child.Target.Text = RWD_UTILS.ToString(math.floor(orderData.Reached)).. '/' ..RWD_UTILS.ToString(orderData.Target)
		
		local orderConfig = ORD_CONFIGS.Orders[orderData.Name]
		
		child.Title.Text = orderConfig.Name
		child.Icon.Image = orderConfig.Icon
		child.Reward.Amount.Text = '+'..math.floor((orderConfig.Difficulties[child.Name] :: ORD_CONFIGS.DifficultyConfig).RewardPerTarget * orderData.Target)
		
		child.Bar.Fill.Size = UDim2.fromScale(orderData.Reached/orderData.Target, 1)
	end
end

-- initialize orders ui
function Order:Init()
	addButtonEffect(close)
	
	for _, child in order.Orders:GetChildren() :: {typeof(order.Orders.Basic)} do
		addButtonEffect(child.Complete)
		addButtonEffect(child.Refresh)
		
		child.Complete.Activated:Connect(function()
			RPS.Remotes.OrderService.CompleteOrder:FireServer(child.Name)
		end)
		child.Refresh.Activated:Connect(function()
			RPS.Remotes.OrderService.RefreshOrder:FireServer(child.Name)
		end)
	end
	
	close.Activated:Connect(function()
		order.Visible = false
	end)
	
	PPS.PromptTriggered:Connect(function(Prompt, Player)
		if Player ~= plr then
			return
		end
		
		if Prompt:HasTag('ViewOrderPrompt') then
			if order.Visible then
				return
			end
			
			order.Visible = true
			
			for _, child in order.Orders:GetChildren() :: {typeof(order.Orders.Basic)} do
				child.Visible = Prompt:GetAttribute('OrderType') == child.Name
			end
			
			Prompt.PromptHidden:Once(function()
				order.Visible = false
			end)
		end
	end)
	
	updateOrders()
	DAT_Client:getChangedSignal('Orders'):Connect(updateOrders)
end

return Order
