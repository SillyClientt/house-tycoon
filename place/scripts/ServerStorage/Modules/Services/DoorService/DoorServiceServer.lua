--!strict
local DoorServiceServer = {}

--// Services
local TWS = game:GetService('TweenService')
local WKS = game:GetService('Workspace')

local SWING = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local OPEN_ANGLE = math.rad(-100)

local closed: {[BasePart]: CFrame} = {}
local frames: {[BasePart]: BasePart} = {}

local function setupDoor(Leaf: BasePart)
	local opening = Leaf.Parent

	if not opening or closed[Leaf] then
		return
	end

	local knob = opening:FindFirstChild('Knob') :: BasePart?
	local knobOffset = if knob then Leaf.CFrame:ToObjectSpace(knob.CFrame) else nil
	local prompt = Instance.new('ProximityPrompt')

	local top = opening:FindFirstChild('Top') :: BasePart?

	closed[Leaf] = if top then top.CFrame:ToObjectSpace(Leaf.CFrame) else Leaf.CFrame

	if top then
		frames[Leaf] = top
	end

	prompt.Name = 'Door'
	prompt.ActionText = 'OPEN'
	prompt.ObjectText = ''
	prompt.HoldDuration = 0.2
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.Parent = Leaf

	prompt.Triggered:Connect(function()
		local open = Leaf:GetAttribute('Open') ~= true
		local top = frames[Leaf]
		local start = if top then top.CFrame * closed[Leaf] else closed[Leaf]
		local hinge = start * CFrame.new(-Leaf.Size.X / 2, 0, 0)
		local target = if open then hinge * CFrame.Angles(0, OPEN_ANGLE, 0) * CFrame.new(Leaf.Size.X / 2, 0, 0) else start

		Leaf:SetAttribute('Open', open)
		Leaf.CanCollide = not open
		prompt.ActionText = if open then 'CLOSE' else 'OPEN'

		TWS:Create(Leaf, SWING, {CFrame = target}):Play()

		if knob and knobOffset then
			TWS:Create(knob, SWING, {CFrame = target * knobOffset}):Play()
		end
	end)

	Leaf.Destroying:Connect(function()
		closed[Leaf] = nil
		frames[Leaf] = nil
	end)
end

local function watch(Lot: Instance)
	for _, child in Lot:GetDescendants() do
		if child:IsA('BasePart') and child.Name == 'Leaf' then
			setupDoor(child)
		end
	end

	Lot.DescendantAdded:Connect(function(Child)
		if Child:IsA('BasePart') and Child.Name == 'Leaf' then
			task.defer(setupDoor, Child)
		end
	end)
end

function DoorServiceServer:Init()
	for _, plot in WKS:WaitForChild('Plots'):GetChildren() do
		for _, lot in plot:WaitForChild('Lots'):GetChildren() do
			watch(lot)
		end
	end
end

return DoorServiceServer
