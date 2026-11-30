--!strict
local PropServiceClient = {}

local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService("Workspace")
local CLS = game:GetService('CollectionService')
local PLS = game:GetService('Players')
local SDS = game:GetService('SoundService')

local PRP_UTILS = require(RPS.Modules.Utils.PropUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local EFX_UTILS = require(RPS.Modules.Utils.EffectsUtils)
local STR_UTILS = require(RPS.Modules.Utils.StringUtils)

local plr = PLS.LocalPlayer :: Player

local open: {[Model]: boolean} = {}
local lastTouch: {[Model]: number} = {}

local lastRequest = 0

-- initialize cutscene service client-side
function PropServiceClient:Init()
	for _, sensor in CLS:GetTagged('GateSensor') :: {BasePart} do
		sensor.Touched:Connect(function(Touch)
			PropServiceClient:LogTouch(sensor, Touch)
		end)
	end
	
	CLS:GetInstanceAddedSignal('GateSensor'):Connect(function(Sensor: BasePart)
		Sensor.Touched:Connect(function(Touch)
			PropServiceClient:LogTouch(Sensor, Touch)
		end)
	end)
	
	for _, sensor in CLS:GetTagged('TreasurySensor') :: {BasePart} do
		PropServiceClient:SetupTreasurySensor(sensor)
	end
	
	CLS:GetInstanceAddedSignal('TreasurySensor'):Connect(function(Sensor: BasePart)
		PropServiceClient:SetupTreasurySensor(Sensor)
	end)
end

-- log touch for gate
function PropServiceClient:LogTouch(Sensor: BasePart, Touch: BasePart)
	local gate = Sensor.Parent :: Model
	local model = Touch:FindFirstAncestorOfClass('Model')
	if not model then
		return
	end

	local human = model:FindFirstChildOfClass('Humanoid')
	if not human then
		return
	end

	lastTouch[gate] = os.clock()

	task.delay(5, function()
		if os.clock() - lastTouch[gate] < 5 then
			return
		end

		open[gate] = nil
		PRP_UTILS.CloseDoor(gate, TweenInfo.new(Sensor:GetAttribute('TweenTime'), Enum.EasingStyle.Cubic))
	end)

	if open[gate] then
		return
	end

	local sound = Sensor:FindFirstChildOfClass('Sound')
	if sound then
		sound:Play()
	end
	
	open[gate] = true
	PRP_UTILS.OpenDoor(gate, TweenInfo.new(Sensor:GetAttribute('TweenTime'), Enum.EasingStyle.Cubic))
end

-- setup treasury sensor
function PropServiceClient:SetupTreasurySensor(Sensor: BasePart)
	local plot = Sensor:FindFirstAncestor('Plot')
	if not plot or plot:GetAttribute('Player') ~= plr.Name then
		return
	end

	local chest = Sensor.Parent :: Model
	local bottom = chest:FindFirstChild('Bottom') :: Model
	local pivot = bottom:FindFirstChild('Pivot') :: BasePart
	local label = Sensor:FindFirstChildWhichIsA('TextLabel', true) :: TextLabel

	Sensor.Touched:Connect(function()
		if os.clock() - lastRequest < 3 then
			return
		end
		
		lastRequest = os.clock()
		
		RPS.Remotes.PlotService.CollectTreasury:FireServer()
		
		local amount = STR_UTILS.GetUncondensedAmount(label.Text)

		PRP_UTILS.OpenTreasureChest(Sensor.Parent :: Model, amount)
		INT_UTILS.GoldBillboardGuiPopup(pivot, label.Text)
		EFX_UTILS.PlaySound(SDS.UI.Treasury, pivot.Position)
	end)
end

return PropServiceClient
