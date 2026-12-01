--!strict
local PlotServiceServer = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local WKS = game:GetService('Workspace')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local ANL_SSignals = require(SSG.Modules.Services.AnalyticsService.AnalyticsServerSignals)
local PLT_SSignals = require(script.Parent.PlotServerSignals)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local CELL = PLT_CONFIGS.CellSize
local HALF = PLT_CONFIGS.CellSize * PLT_CONFIGS.MaxCells / 2

local playerPlots: {[Player]: Model} = {}

local colors = {
	Error = Color3.fromRGB(255, 90, 90),
	Good = Color3.fromRGB(90, 255, 120)
}

local function notify(Player: Player, Message: string, Color: Color3, Sound: string)
	RPS.Remotes.InterfaceService.Notify:FireClient(Player, Message, Color, Sound)
end

local function pay(Player: Player, Cost: number, Tag: string): boolean
	if DAT_Server:get(Player, 'Dirhams') < Cost then
		notify(Player, 'NOT ENOUGH DIRHAMS!', colors.Error, 'Error')
		return false
	end

	if Cost > 0 then
		ECN_SSignals.Deduct:Fire(Player, {Dirhams = Cost, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, Tag)
	end

	return true
end

local function setLabel(Holder: Instance, Text: string)
	for _, label in Holder:GetDescendants() do
		if label:IsA('TextLabel') and label.Name == 'Label' then
			label.Text = Text
		end
	end
end

local function clearLot(Lot: Instance)
	Lot:SetAttribute('Level', 1)

	for story = 1, PLT_CONFIGS.MaxStories do
		local storyLot = if story == 1 then Lot else Lot:FindFirstChild('Story'..story)
		local builds = storyLot and storyLot:FindFirstChild('Builds')

		if builds then
			for _, folder in builds:GetChildren() do
				folder:ClearAllChildren()
			end
		end

		if storyLot then
			storyLot:SetAttribute('Ceiling', nil)
		end
	end

	BLD_UTILS.Restack(Lot)
end

local function makeStories(Lot: Instance)
	local area = Lot:FindFirstChild('Area') :: BasePart

	for story = 2, PLT_CONFIGS.MaxStories do
		if Lot:FindFirstChild('Story'..story) then
			continue
		end

		local storyLot = Instance.new('Model')
		storyLot.Name = 'Story'..story
		storyLot:SetAttribute('Story', story)

		local storyArea = area:Clone()
		storyArea.CFrame = area.CFrame + Vector3.new(0, (story - 1) * BLD_CONFIGS.WallHeight, 0)
		storyArea.Parent = storyLot

		local builds = Instance.new('Folder')
		builds.Name = 'Builds'
		builds.Parent = storyLot

		for _, name in {'Walls', 'Floors', 'Furniture', 'Roofs', 'Trims'} do
			local folder = Instance.new('Folder')
			folder.Name = name
			folder.Parent = builds
		end

		storyLot.Parent = Lot
	end
end

function PlotServiceServer:Init()
	for _, plot in WKS.Plots:GetChildren() do
		if not plot:IsA('Model') then
			continue
		end

		for _, lot in (plot:FindFirstChild('Lots') :: Folder):GetChildren() do
			makeStories(lot)
		end

		local claimPrompt = plot:FindFirstChild('ClaimPad'):FindFirstChildOfClass('ProximityPrompt') :: ProximityPrompt
		local roadPrompt = (plot:FindFirstChild('RoadSign') :: Model).PrimaryPart:FindFirstChildOfClass('ProximityPrompt') :: ProximityPrompt

		claimPrompt.Triggered:Connect(function(Player)
			PlotServiceServer:Claim(Player, plot)
		end)

		roadPrompt.Triggered:Connect(function(Player)
			PlotServiceServer:UpgradeRoad(Player, plot)
		end)

		plot:SetAttribute('RoadLevel', 1)
		PlotServiceServer:Refresh(plot)
	end

	RPS.Remotes.PlotService.UpgradeLot.OnServerEvent:Connect(function(Player, LotName)
		local plot = playerPlots[Player]
		local lot = plot and typeof(LotName) == 'string' and (plot:FindFirstChild('Lots') :: Folder):FindFirstChild(LotName)

		if lot then
			PlotServiceServer:UpgradeLot(Player, lot)
		end
	end)

	RPS.Remotes.PlotService.UpgradeRoad.OnServerEvent:Connect(function(Player)
		local plot = playerPlots[Player]

		if plot then
			PlotServiceServer:UpgradeRoad(Player, plot)
		end
	end)

	PLS.PlayerRemoving:Connect(function(Player: Player)
		PlotServiceServer:Release(Player)
	end)
end

local function padSpot(Plot: Model): CFrame?
	local pad = Plot:FindFirstChild('ClaimPad')

	if pad and pad:IsA('BasePart') then
		return pad.CFrame
	elseif pad and pad:IsA('Model') then
		return pad:GetPivot()
	end

	return nil
end

-- new players get the closest free street straight away, so they can start building at once
function PlotServiceServer:ClaimFirst(Player: Player)
	if playerPlots[Player] then
		return
	end

	local character = Player.Character or Player.CharacterAdded:Wait()
	local root = character:WaitForChild('HumanoidRootPart', 10) :: BasePart?
	local best: Model? = nil
	local bestDistance = math.huge

	for _, plot in WKS.Plots:GetChildren() do
		local spot = plot:IsA('Model') and not plot:GetAttribute('Owner') and padSpot(plot)

		if spot then
			local distance = if root then (spot.Position - root.Position).Magnitude else 0

			if distance < bestDistance then
				best = plot
				bestDistance = distance
			end
		end
	end

	if not best or Player.Parent ~= PLS or playerPlots[Player] then
		return
	end

	PlotServiceServer:Claim(Player, best)

	local spot = padSpot(best)

	if spot and root and root.Parent then
		character:PivotTo(spot + Vector3.new(0, 4, 0))
	end
end

function PlotServiceServer:GetPlot(Player: Player): Model?
	return playerPlots[Player]
end

function PlotServiceServer:GetLot(Player: Player, LotName: any): Model?
	local plot = playerPlots[Player]

	if not plot or typeof(LotName) ~= 'string' then
		return nil
	end

	local parts = string.split(LotName, '/')
	local lot = (plot:FindFirstChild('Lots') :: Folder):FindFirstChild(parts[1])

	if not lot or not lot:IsA('Model') or lot:GetAttribute('Unlocked') ~= true or lot:GetAttribute('State') == 'Rented' then
		return nil
	end

	local story = tonumber(parts[2])

	if story and story > 1 then
		return lot:FindFirstChild('Story'..story) :: Model?
	end

	return lot
end

function PlotServiceServer:Claim(Player: Player, Plot: Model)
	if playerPlots[Player] then
		notify(Player, 'YOU ALREADY HAVE A STREET!', colors.Error, 'Error')
		return
	end

	if Plot:GetAttribute('Owner') then
		notify(Player, 'SOMEBODY ALREADY LIVES HERE!', colors.Error, 'Error')
		return
	end

	playerPlots[Player] = Plot

	Plot:SetAttribute('Owner', Player.UserId)
	Plot:SetAttribute('OwnerName', Player.DisplayName)
	Plot:SetAttribute('RoadLevel', 1)

	PlotServiceServer:Refresh(Plot)

	notify(Player, 'WOOHOO! THIS STREET IS ALL YOURS!', colors.Good, 'ClaimPlot')
	PLT_SSignals.Claimed:Fire(Player, Plot)
end

function PlotServiceServer:UpgradeRoad(Player: Player, Plot: Model)
	if playerPlots[Player] ~= Plot then
		return
	end

	local level = Plot:GetAttribute('RoadLevel') :: number
	local nextRoad = PLT_CONFIGS.Roads[level + 1]

	if not nextRoad or not pay(Player, nextRoad.Cost, 'Road') then
		return
	end

	Plot:SetAttribute('RoadLevel', level + 1)
	PlotServiceServer:Refresh(Plot)
	ANL_SSignals.Track:Fire(Player, 'RoadUpgraded', level + 1)

	notify(Player, 'NEW ROAD! MORE HOUSES TO BUILD!', colors.Good, 'ClaimReward')
end

function PlotServiceServer:UpgradeLot(Player: Player, Lot: Instance)
	local plot = playerPlots[Player]

	if not plot or not Lot:IsDescendantOf(plot) or Lot:GetAttribute('Unlocked') ~= true then
		return
	end

	local level = Lot:GetAttribute('Level') :: number
	local nextLot = PLT_CONFIGS.Lots[level + 1]

	if not nextLot or not pay(Player, nextLot.Cost, 'Lot') then
		return
	end

	Lot:SetAttribute('Level', level + 1)
	PlotServiceServer:Refresh(plot)
	ANL_SSignals.Track:Fire(Player, 'LotUpgraded', level + 1)

	notify(Player, 'YOUR YARD GOT BIGGER!', colors.Good, 'ClaimReward')
end

function PlotServiceServer:Release(Player: Player)
	local plot = playerPlots[Player]

	if not plot then
		return
	end

	playerPlots[Player] = nil

	PLT_SSignals.Released:Fire(plot, Player)

	plot:SetAttribute('Owner', nil)
	plot:SetAttribute('OwnerName', nil)
	plot:SetAttribute('RoadLevel', 1)

	for _, lot in (plot:FindFirstChild('Lots') :: Folder):GetChildren() do
		clearLot(lot)
	end

	PlotServiceServer:Refresh(plot)
end

function PlotServiceServer:Refresh(Plot: Model)
	local layout = PLT_CONFIGS.Layout
	local origin = (Plot:FindFirstChild('Origin') :: BasePart).CFrame
	local roadLevel = Plot:GetAttribute('RoadLevel') :: number
	local ownerName = Plot:GetAttribute('OwnerName')

	if ownerName then
		setLabel(Plot:FindFirstChild('StreetSign') :: Instance, string.upper(ownerName)..'\'S STREET')
	else
		setLabel(Plot:FindFirstChild('StreetSign') :: Instance, 'CLAIM ME!')
	end

	for _, segment in (Plot:FindFirstChild('Road') :: Folder):GetChildren() do
		local index = segment:GetAttribute('Segment') :: number
		local unlocked = index <= roadLevel

		for _, part in segment:GetDescendants() do
			if not part:IsA('BasePart') then
				continue
			end

			if part.Name == 'Asphalt' then
				part.Color = unlocked and Color3.fromRGB(70, 70, 80) or Color3.fromRGB(150, 110, 70)
				part.Material = unlocked and Enum.Material.Asphalt or Enum.Material.Ground
			elseif part.Name == 'Line' then
				part.Transparency = unlocked and 0 or 1
			elseif part:IsDescendantOf(segment:FindFirstChild('Barrier') :: Instance) then
				part.Transparency = index == roadLevel + 1 and 0 or 1
				part.CanCollide = index == roadLevel + 1
			end
		end
	end

	local roadSign = Plot:FindFirstChild('RoadSign') :: Model
	local nextRoad = PLT_CONFIGS.Roads[roadLevel + 1]
	local signDistance = layout.PlazaDepth + roadLevel * layout.SegmentLength - 3
	local signHeight = 3 + (roadSign.PrimaryPart :: BasePart).Size.Y / 2

	roadSign:PivotTo(origin * CFrame.new(layout.RoadWidth / 2 + layout.SidewalkWidth + 5, signHeight, -signDistance) * CFrame.Angles(0, math.rad(180), 0))
	roadSign:SetAttribute('Maxed', nextRoad == nil)

	if nextRoad then
		setLabel(roadSign, 'MORE ROAD!\n'..INT_UTILS.FormatNumber(nextRoad.Cost)..' DIRHAMS')
	else
		setLabel(roadSign, 'STREET MAXED!')
	end

	for _, lot in (Plot:FindFirstChild('Lots') :: Folder):GetChildren() do
		local unlocked = (lot:GetAttribute('Segment') :: number) <= roadLevel
		local level = lot:GetAttribute('Level') :: number
		local cells = PLT_CONFIGS.Lots[level].Cells
		local area = GRD_UTILS.GetArea(lot)
		local ground = lot:FindFirstChild('Ground') :: BasePart
		local board = lot:FindFirstChild('Board') :: BasePart
		local nextLot = PLT_CONFIGS.Lots[level + 1]

		lot:SetAttribute('Unlocked', unlocked)

		ground.Size = Vector3.new(cells * CELL, 1, cells * CELL)
		ground.CFrame = area.CFrame * CFrame.new(0, -0.5, -HALF + cells * CELL / 2)
		ground.Transparency = unlocked and 0 or 1
		ground.CanCollide = unlocked
		ground.CanQuery = unlocked

		board:SetAttribute('Maxed', nextLot == nil)

		for _, part in board:GetDescendants() do
			if part:IsA('BasePart') then
				part.Transparency = unlocked and 0 or 1
				part.CanCollide = unlocked
			end
		end

		board.Transparency = unlocked and 0 or 1
		board.CanCollide = unlocked
	end
end

return PlotServiceServer
