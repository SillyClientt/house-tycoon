--!strict
local PlotServiceClient = {}

--// Services
local PLS = game:GetService('Players')
local WKS = game:GetService('Workspace')
local RPS = game:GetService('ReplicatedStorage')

--// Modules
local PLT_CSignals = require(script.Parent.PlotClientSignals)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local INP_UTILS = require(RPS.Modules.Utils.InputUtils)

local plr = PLS.LocalPlayer

local myPlot: Model? = nil
local story = 1

local function setPrompt(Holder: Instance?, Enabled: boolean)
	local prompt = Holder and Holder:FindFirstChildOfClass('ProximityPrompt')

	if prompt then
		prompt.Enabled = Enabled
	end
end

local function isOpen(Lot: Instance): boolean
	return Lot:GetAttribute('Unlocked') == true and Lot:GetAttribute('State') ~= 'Rented'
end

local function refreshBoard(Lot: Instance)
	local board = Lot:FindFirstChild('Board')

	if board then
		setPrompt(board:FindFirstChild('LookPoint'), Lot:GetAttribute('Unlocked') == true)
	end
end

function PlotServiceClient:Init()
	local plots = WKS:WaitForChild('Plots')

	for _, plot in plots:GetChildren() do
		plot:GetAttributeChangedSignal('Owner'):Connect(function()
			PlotServiceClient:Refresh()
		end)

		plot:GetAttributeChangedSignal('RoadLevel'):Connect(function()
			PlotServiceClient:Refresh()
		end)

		for _, lot in plot:WaitForChild('Lots'):GetChildren() do
			lot:GetAttributeChangedSignal('Unlocked'):Connect(function()
				PlotServiceClient:Refresh()
			end)

			for _, name in {'Level', 'State', 'Complete'} do
				lot:GetAttributeChangedSignal(name):Connect(function()
					PlotServiceClient:Refresh()
				end)
			end
		end
	end

	PlotServiceClient:Refresh()
end

function PlotServiceClient:Refresh()
	local owned: Model? = nil

	for _, plot in WKS.Plots:GetChildren() do
		if plot:IsA('Model') and plot:GetAttribute('Owner') == plr.UserId then
			owned = plot
		end
	end

	for _, plot in WKS.Plots:GetChildren() do
		local mine = plot == owned
		local roadSign = plot:FindFirstChild('RoadSign') :: Model?

		setPrompt(plot:FindFirstChild('ClaimPad'), owned == nil and plot:GetAttribute('Owner') == nil)
		setPrompt(roadSign and roadSign.PrimaryPart, mine and roadSign ~= nil and roadSign:GetAttribute('Maxed') ~= true)

		if mine then
			setPrompt(plot:FindFirstChild('LikeSign'), false)
		end

		for _, lot in plot:WaitForChild('Lots'):GetChildren() do
			refreshBoard(lot)
		end
	end

	if owned ~= myPlot then
		myPlot = owned
		PLT_CSignals.PlotChanged:Fire(owned)
	end
end

function PlotServiceClient:GetPlot(): Model?
	return myPlot
end

function PlotServiceClient:GetLots(): {Model}
	local lots = {}

	if not myPlot then
		return lots
	end

	for _, lot in (myPlot:FindFirstChild('Lots') :: Folder):GetChildren() do
		if lot:IsA('Model') and isOpen(lot) then
			table.insert(lots, lot)
		end
	end

	return lots
end

function PlotServiceClient:GetAllLots(): {Model}
	local lots = {}

	if not myPlot then
		return lots
	end

	for _, lot in (myPlot:FindFirstChild('Lots') :: Folder):GetChildren() do
		if lot:IsA('Model') and lot:GetAttribute('Unlocked') == true then
			table.insert(lots, lot)
		end
	end

	table.sort(lots, function(A, B)
		return A.Name < B.Name
	end)

	return lots
end

function PlotServiceClient:GoToLot(Lot: Instance)
	local character = plr.Character
	local board = Lot:FindFirstChild('Board') :: BasePart?

	if not character or not board then
		return
	end

	local spot = (board.CFrame * CFrame.new(0, -4, -11)).Position
	local look = Vector3.new(board.Position.X, spot.Y, board.Position.Z)

	local camera = WKS.CurrentCamera

	character:PivotTo(CFrame.lookAt(spot, look))
	camera.CFrame = CFrame.lookAt(spot + (spot - look).Unit * 10 + Vector3.new(0, 4, 0), board.Position)
end

function PlotServiceClient:BringHome()
	local character = plr.Character
	local root = character and character:FindFirstChild('HumanoidRootPart') :: BasePart?
	local lots = PlotServiceClient:GetAllLots()

	if not root or #lots == 0 then
		return
	end

	for _, lot in lots do
		local area = GRD_UTILS.GetArea(lot)
		local offset = area.CFrame:PointToObjectSpace(root.Position)

		if math.abs(offset.X) < area.Size.X / 2 + 16 and math.abs(offset.Z) < area.Size.Z / 2 + 16 then
			return
		end
	end

	PlotServiceClient:GoToLot(lots[1])
end

function PlotServiceClient:GetLotOf(Object: Instance): Model?
	if not myPlot then
		return nil
	end

	local lots = myPlot:FindFirstChild('Lots')
	local current: Instance? = Object
	local storyLot: Model? = nil

	while current and current.Parent ~= lots do
		if current:IsA('Model') and current:GetAttribute('Story') then
			storyLot = current
		end

		current = current.Parent
	end

	if current and current:IsA('Model') and isOpen(current) then
		return storyLot or current
	end

	return nil
end

function PlotServiceClient:GetStory(): number
	return story
end

function PlotServiceClient:SetStory(Story: number)
	local clamped = math.clamp(Story, 1, PLT_CONFIGS.MaxStories)

	if clamped ~= story then
		story = clamped
		PLT_CSignals.StoryChanged:Fire(story)
	end
end

function PlotServiceClient:GetStoryLots(): {Model}
	local lots = {}

	for _, lot in PlotServiceClient:GetLots() do
		local storyLot = if story == 1 then lot else lot:FindFirstChild('Story'..story)

		if storyLot and storyLot:IsA('Model') then
			table.insert(lots, storyLot)
		end
	end

	return lots
end

function PlotServiceClient:PickLot(Offset: ((Model) -> number)?): (Model?, Vector3?)
	local ray = INP_UTILS.GetRay()

	if ray.Direction.Y >= -0.01 then
		return nil, nil
	end

	local best: Model?, bestPoint: Vector3?, bestDistance = nil, nil, math.huge

	for _, lot in PlotServiceClient:GetStoryLots() do
		local height = GRD_UTILS.GetArea(lot).Position.Y + (if Offset then Offset(lot) else 0)
		local point = ray.Origin + ray.Direction * ((height - ray.Origin.Y) / ray.Direction.Y)
		local x, z = GRD_UTILS.ToGrid(lot, point)
		local bounds = GRD_UTILS.GetBounds(lot)
		local distance = (point - ray.Origin).Magnitude

		if x >= bounds.X0 - 0.5 and x <= bounds.X1 + 0.5 and z >= bounds.Z0 - 0.5 and z <= bounds.Z1 + 0.5 and distance < bestDistance then
			best, bestPoint, bestDistance = lot, point, distance
		end
	end

	return best, bestPoint
end

return PlotServiceClient
