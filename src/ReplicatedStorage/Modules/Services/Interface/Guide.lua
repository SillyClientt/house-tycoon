--!strict
local Guide = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')
local RNS = game:GetService('RunService')

local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local BLD_Client = require(RPS.Modules.Services.BuildService.BuildServiceClient)
local BRD_Client = require(RPS.Modules.Services.BoardService.BoardServiceClient)
local JOB_UTILS = require(RPS.Modules.Utils.JobUtils)
local TUT_CONFIGS = require(RPS.Modules.Configs.TutorialConfigs)

local plr = PLS.LocalPlayer :: Player

local YELLOW = Color3.fromRGB(255, 214, 50)
local ORANGE = Color3.fromRGB(255, 140, 40)
local HIDE_DISTANCE = 14
local LEAD = 6

local walker: Model
local pointer: Model
local target: BasePart? = nil

local function part(Class: string, Size: Vector3, Offset: CFrame, Color: Color3, Parent: Model): BasePart
	local new = Instance.new(Class) :: BasePart
	new.Anchored = true
	new.CanCollide = false
	new.CanQuery = false
	new.CanTouch = false
	new.CastShadow = false
	new.Material = Enum.Material.Neon
	new.Color = Color
	new.Size = Size
	new.CFrame = Offset
	new.Parent = Parent

	return new
end

local function makeArrow(Name: string, Scale: number): Model
	local arrow = Instance.new('Model')
	arrow.Name = Name

	local thick = 0.4 * Scale
	local headWidth = 1.1 * Scale
	local headLength = 1.6 * Scale
	local shaftLength = 2.2 * Scale

	local shaft = part('Part', Vector3.new(0.8 * Scale, thick, shaftLength), CFrame.new(0, 0, shaftLength / 2), YELLOW, arrow)
	shaft.Name = 'Shaft'

	part('WedgePart', Vector3.new(thick, headWidth, headLength), CFrame.new(headWidth / 2, 0, -headLength / 2) * CFrame.Angles(0, 0, -math.pi / 2), ORANGE, arrow)
	part('WedgePart', Vector3.new(thick, headWidth, headLength), CFrame.new(-headWidth / 2, 0, -headLength / 2) * CFrame.Angles(0, 0, math.pi / 2), ORANGE, arrow)

	arrow.PrimaryPart = shaft
	arrow:SetAttribute('Offset', shaftLength / 2)
	arrow.Parent = WKS:WaitForChild('Temp')

	return arrow
end

local function place(Arrow: Model, At: CFrame)
	Arrow:PivotTo(At * CFrame.new(0, 0, Arrow:GetAttribute('Offset') :: number))
end

local function setVisible(Arrow: Model, Visible: boolean)
	for _, piece in Arrow:GetChildren() do
		if piece:IsA('BasePart') then
			piece.Transparency = if Visible then 0 else 1
		end
	end
end

local function hasJob(): boolean
	for _, lot in PLT_Client:GetLots() do
		if JOB_UTILS.GetStyle(lot) then
			return true
		end
	end

	return false
end

-- the arrows stop once the player has finished a few houses
local function stillLearning(): boolean
	local stats = plr:FindFirstChild('leaderstats')
	local houses = stats and stats:FindFirstChild('Houses') :: IntValue?

	return houses == nil or houses.Value < TUT_CONFIGS.GuideHouses
end

local function getTarget(): BasePart?
	local plot = PLT_Client:GetPlot()
	local root = plr.Character and plr.Character:FindFirstChild('HumanoidRootPart') :: BasePart?

	if not plot then
		local best: BasePart? = nil
		local distance = math.huge

		for _, other in WKS.Plots:GetChildren() do
			local pad = other:FindFirstChild('ClaimPad') :: BasePart?

			if pad and other:GetAttribute('Owner') == nil and root then
				local gap = (pad.Position - root.Position).Magnitude

				if gap < distance then
					best, distance = pad, gap
				end
			end
		end

		return best
	end

	for _, lot in PLT_Client:GetLots() do
		if lot:GetAttribute('Complete') == true then
			return lot:FindFirstChild('Board') :: BasePart?
		end
	end

	if hasJob() then
		return nil
	end

	local first = PLT_Client:GetLots()[1]

	return first and first:FindFirstChild('Board') :: BasePart?
end

local function refreshTarget()
	local root = plr.Character and plr.Character:FindFirstChild('HumanoidRootPart') :: BasePart?
	local busy = BLD_Client:GetMode() ~= 'None' or BRD_Client:GetFocused() ~= nil
	local found = if stillLearning() then getTarget() else nil

	target = if found and root and not busy and (found.Position - root.Position).Magnitude > HIDE_DISTANCE then found else nil
end

local function render()
	local root = plr.Character and plr.Character:FindFirstChild('HumanoidRootPart') :: BasePart?
	local goal = target

	setVisible(walker, goal ~= nil and root ~= nil)
	setVisible(pointer, goal ~= nil)

	if not goal or not root then
		return
	end

	local bob = math.sin(os.clock() * 5) * 0.3
	local flat = Vector3.new(goal.Position.X - root.Position.X, 0, goal.Position.Z - root.Position.Z)

	if flat.Magnitude > 0.1 then
		local start = root.Position + flat.Unit * LEAD + Vector3.new(0, -0.3 + bob, 0)

		place(walker, CFrame.lookAt(start, start + flat.Unit))
	end

	local top = goal.Position + Vector3.new(0, goal.Size.Y / 2 + 9 + bob * 3, 0)

	place(pointer, CFrame.new(top) * CFrame.Angles(0, os.clock() * 2, 0) * CFrame.Angles(-math.pi / 2, 0, 0))
end

function Guide:Init()
	walker = makeArrow('GuideWalker', 1.4)
	pointer = makeArrow('GuidePointer', 2.4)

	setVisible(walker, false)
	setVisible(pointer, false)

	RNS.RenderStepped:Connect(render)

	task.spawn(function()
		while true do
			refreshTarget()
			task.wait(0.25)
		end
	end)
end

return Guide
