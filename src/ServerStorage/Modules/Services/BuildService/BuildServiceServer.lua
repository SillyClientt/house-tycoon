--!strict
local BuildServiceService = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local WKS = game:GetService('Workspace')

--// Modules
local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local ANL_SSignals = require(SSG.Modules.Services.AnalyticsService.AnalyticsServerSignals)
local PLT_Server = require(SSG.Modules.Services.PlotService.PlotServiceServer)
local FRN_Server = require(SSG.Modules.Services.FurnitureService.FurnitureServiceServer)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)

local remotes = RPS.Remotes.BuildService

local lastRequest: {[Player]: number} = {}

local function checkRequest(Player: Player): boolean
	local now = os.clock()

	if now - (lastRequest[Player] or 0) < 0.08 then
		return false
	end

	lastRequest[Player] = now
	return true
end

local function isGridNumber(Number: any): boolean
	return typeof(Number) == 'number' and Number == math.floor(Number) and Number >= -1 and Number <= PLT_CONFIGS.MaxCells + 1
end

local function notify(Player: Player, Message: string, Good: boolean)
	if Good then
		RPS.Remotes.InterfaceService.Notify:FireClient(Player, Message, Color3.fromRGB(90, 255, 120))
	else
		RPS.Remotes.InterfaceService.Notify:FireClient(Player, Message, Color3.fromRGB(255, 90, 90), 'Error')
	end
end

local function canAfford(Player: Player, Cost: number): boolean
	if DAT_Server:get(Player, 'Dirhams') < Cost then
		notify(Player, 'NOT ENOUGH DIRHAMS!', false)
		return false
	end

	return true
end

local function pay(Player: Player, Cost: number, Tag: string)
	if Cost > 0 then
		ECN_SSignals.Deduct:Fire(Player, {Dirhams = Cost, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, Tag)
	end
end

local function refund(Player: Player, Cost: number, Tag: string)
	if Cost > 0 then
		ECN_SSignals.Reward:Fire(Player, {Dirhams = Cost, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, Tag)
	end
end

local function tag(Item: Instance, Player: Player, Category: string, Id: string, Cost: number)
	Item:SetAttribute('Owner', Player.UserId)
	Item:SetAttribute('Category', Category)
	Item:SetAttribute('Id', Id)
	Item:SetAttribute('Cost', Cost)
end

local function getItemLot(Player: Player, Item: any): (Instance?, string?)
	if typeof(Item) ~= 'Instance' then
		return nil, nil
	end

	local plot = PLT_Server:GetPlot(Player)
	local folder = Item.Parent
	local builds = folder and folder.Parent
	local lot = builds and builds.Parent

	local root = lot and GRD_UTILS.GetRoot(lot)

	if not plot or not folder or not builds or not lot or not root or builds.Name ~= 'Builds' or root.Parent ~= plot:FindFirstChild('Lots') then
		return nil, nil
	end

	if root:GetAttribute('State') == 'Rented' then
		notify(Player, 'A FAMILY LIVES HERE! END THE RENT FIRST!', false)
		return nil, nil
	end

	return lot, folder.Name
end

local MAX = PLT_CONFIGS.MaxCells

local function merge(Keys: {string}, Extra: {string}?): {string}
	if not Extra then
		return Keys
	end

	local merged = table.clone(Keys)

	for _, key in Extra do
		if not table.find(merged, key) then
			table.insert(merged, key)
		end
	end

	return merged
end

local function mirrorEdge(Key: string): string?
	local dir, x, z = GRD_UTILS.ParseEdgeKey(Key)

	if not dir then
		return nil
	end

	return GRD_UTILS.EdgeKey(dir, if dir == 'H' then MAX - 1 - x else MAX - x, z)
end

local function getShape(Shape: any): string
	return if BLD_UTILS.IsRoofShape(Shape) then Shape else 'Flat'
end

local function placeCells(Player: Player, Lot: Instance, Category: string, Id: string, Cells: {string}, Shape: string?)
	local config = BLD_CONFIGS[Category][Id]
	local valid = {}

	for _, key in Cells do
		if BLD_UTILS.CanPlaceCell(Lot, Category, key) then
			table.insert(valid, key)
		end
	end

	if #valid == 0 then
		return
	end

	local cost = #valid * config.Cost

	if not canAfford(Player, cost) then
		return
	end

	local folder = BLD_UTILS.GetFolder(Lot, Category)

	for _, key in valid do
		local piece = BLD_UTILS.CreateCell(Lot, Category, config, key)
		tag(piece, Player, Category, Id, config.Cost)

		if Category == 'Roofs' and Shape and Shape ~= 'Flat' then
			piece:SetAttribute('Shape', Shape)
		end

		piece.Parent = folder
	end

	pay(Player, cost, Category)
	ANL_SSignals.Track:Fire(Player, if Category == 'Roofs' then 'RoofPlaced' else 'FloorPlaced', #valid, GRD_UTILS.GetRoot(Lot).Name)
end

local function watchTrims(Lot: Instance)
	local queued = false

	local function queue()
		if queued then
			return
		end

		queued = true

		task.defer(function()
			queued = false
			BLD_UTILS.RefreshTrims(Lot)
		end)
	end

	for _, name in {'Walls', 'Roofs'} do
		local folder = BLD_UTILS.GetFolder(Lot, name)

		folder.ChildAdded:Connect(queue)
		folder.ChildRemoved:Connect(queue)
	end

	queue()
end

local function replaceOpening(Player: Player, Lot: Instance, Item: Instance, OpeningId: string, WallId: string, Tag: string)
	local config = BLD_CONFIGS.Openings[OpeningId]
	local wallConfig = BLD_CONFIGS.Walls[WallId]
	local oldCost = Item:GetAttribute('Cost')

	if typeof(oldCost) ~= 'number' then
		return
	end

	local newCost = wallConfig.Cost + config.Cost
	local difference = newCost - oldCost

	if difference > 0 and not canAfford(Player, difference) then
		return
	end

	local opening = BLD_UTILS.CreateOpening(Lot, config, wallConfig, Item.Name)
	tag(opening, Player, 'Openings', OpeningId, newCost)
	opening:SetAttribute('WallId', WallId)

	if Tag ~= 'Paint' and typeof(Item:GetAttribute('Tint')) == 'Color3' then
		opening:SetAttribute('Tint', Item:GetAttribute('Tint'))
		BLD_UTILS.ApplyLook(opening)
	end

	Item:Destroy()
	opening.Parent = BLD_UTILS.GetFolder(Lot, 'Walls')

	if difference > 0 then
		pay(Player, difference, Tag)
	else
		refund(Player, -difference, Tag)
	end
end

local function getRise(Rise: any): number
	for _, option in BLD_CONFIGS.WallRises do
		if option.Rise == Rise then
			return Rise
		end
	end

	return 1
end

local function setCeiling(Lot: Instance, Height: number)
	local walls = BLD_UTILS.GetFolder(Lot, 'Walls')

	Lot:SetAttribute('Ceiling', if Height == BLD_CONFIGS.WallHeight then nil else Height)

	for _, item in walls:GetChildren() do
		if item:GetAttribute('Category') == 'Openings' then
			local config = BLD_CONFIGS.Openings[item:GetAttribute('Id') :: any]
			local wallConfig = BLD_CONFIGS.Walls[item:GetAttribute('WallId') :: any]

			if config and wallConfig then
				local opening = BLD_UTILS.CreateOpening(Lot, config, wallConfig, item.Name)

				for name, value in item:GetAttributes() do
					opening:SetAttribute(name, value)
				end

				BLD_UTILS.ApplyLook(opening)
				item:Destroy()
				opening.Parent = walls
			end
		elseif item:IsA('BasePart') then
			local dir, x, z = GRD_UTILS.ParseEdgeKey(item.Name)
			local height = Height * BLD_UTILS.GetRise(item)

			if dir then
				item.Size = Vector3.new(item.Size.X, height, item.Size.Z)
				item.CFrame = GRD_UTILS.GetEdgeCFrame(Lot, dir, x, z, height)
			end
		end
	end

	for _, roof in BLD_UTILS.GetFolder(Lot, 'Roofs'):GetChildren() do
		local x, z = GRD_UTILS.ParseCellKey(roof.Name)

		if x and roof:IsA('BasePart') then
			roof.CFrame = BLD_UTILS.GetRoofCFrame(Lot, x, z)
		end
	end

	FRN_Server:Resize(Lot)
	BLD_UTILS.GetFolder(Lot, 'Trims'):ClearAllChildren()
	BLD_UTILS.Restack(Lot)
	BLD_UTILS.RefreshTrims(Lot)
end

function BuildServiceService:Init()
	for _, plot in WKS:WaitForChild('Plots'):GetChildren() do
		for _, lot in plot:WaitForChild('Lots'):GetChildren() do
			for _, story in BLD_UTILS.GetStories(lot) do
				watchTrims(story)
			end
		end
	end

	PLS.PlayerRemoving:Connect(function(Player: Player)
		lastRequest[Player] = nil
	end)

	remotes.Ceiling.OnServerEvent:Connect(function(Player, LotName: any, Height: any)
		if not checkRequest(Player) or not table.find(BLD_CONFIGS.Ceilings, Height) then
			return
		end

		local lot = PLT_Server:GetLot(Player, LotName)

		if lot and BLD_UTILS.GetCeiling(lot) ~= Height then
			setCeiling(lot, Height)
		end
	end)

	remotes.PlaceWalls.OnServerEvent:Connect(function(Player, LotName: any, Id: any, AX: any, AZ: any, BX: any, BZ: any, Mirror: any, Rise: any)
		if not checkRequest(Player) or typeof(Id) ~= 'string' or not BLD_CONFIGS.Walls[Id] or BLD_CONFIGS.Walls[Id].Hidden then
			return
		end

		if not isGridNumber(AX) or not isGridNumber(AZ) or not isGridNumber(BX) or not isGridNumber(BZ) then
			return
		end

		local lot = PLT_Server:GetLot(Player, LotName)

		if not lot then
			return
		end

		local config = BLD_CONFIGS.Walls[Id]
		local valid = {}

		local bounds = GRD_UTILS.GetBounds(lot)
		local keys = merge((GRD_UTILS.GetWallEdges(AX, AZ, BX, BZ, bounds)), if Mirror == true then (GRD_UTILS.GetWallEdges(MAX - AX, AZ, MAX - BX, BZ, bounds)) else nil)

		for _, key in keys do
			if BLD_UTILS.CanPlaceWall(lot, key) then
				table.insert(valid, key)
			end
		end

		if #valid == 0 then
			return
		end

		local cost = #valid * config.Cost

		if not canAfford(Player, cost) then
			return
		end

		local folder = BLD_UTILS.GetFolder(lot, 'Walls')

		for _, key in valid do
			local wall = BLD_UTILS.CreateWall(lot, config, key, getRise(Rise))
			tag(wall, Player, 'Walls', Id, config.Cost)
			wall.Parent = folder
		end

		pay(Player, cost, 'Walls')
		ANL_SSignals.Track:Fire(Player, 'WallPlaced', #valid, GRD_UTILS.GetRoot(lot).Name)
	end)

	remotes.PlaceFloors.OnServerEvent:Connect(function(Player, LotName: any, Id: any, AX: any, AZ: any, BX: any, BZ: any, Mirror: any)
		if not checkRequest(Player) or typeof(Id) ~= 'string' or not BLD_CONFIGS.Floors[Id] or BLD_CONFIGS.Floors[Id].Hidden then
			return
		end

		if not isGridNumber(AX) or not isGridNumber(AZ) or not isGridNumber(BX) or not isGridNumber(BZ) then
			return
		end

		local lot = PLT_Server:GetLot(Player, LotName)

		if lot then
			local bounds = GRD_UTILS.GetBounds(lot)

			placeCells(Player, lot, 'Floors', Id, merge(GRD_UTILS.GetRectCells(AX, AZ, BX, BZ, bounds), if Mirror == true then GRD_UTILS.GetRectCells(MAX - 1 - AX, AZ, MAX - 1 - BX, BZ, bounds) else nil))
		end
	end)

	remotes.PlaceRoofs.OnServerEvent:Connect(function(Player, LotName: any, Id: any, AX: any, AZ: any, BX: any, BZ: any, Mirror: any, Shape: any)
		if not checkRequest(Player) or typeof(Id) ~= 'string' or not BLD_CONFIGS.Roofs[Id] then
			return
		end

		if not isGridNumber(AX) or not isGridNumber(AZ) or not isGridNumber(BX) or not isGridNumber(BZ) then
			return
		end

		local lot = PLT_Server:GetLot(Player, LotName)

		if lot then
			local bounds = GRD_UTILS.GetBounds(lot)

			placeCells(Player, lot, 'Roofs', Id, merge(GRD_UTILS.GetRectCells(AX, AZ, BX, BZ, bounds), if Mirror == true then GRD_UTILS.GetRectCells(MAX - 1 - AX, AZ, MAX - 1 - BX, BZ, bounds) else nil), getShape(Shape))
		end
	end)

	for remote, category in {FillRoom = 'Floors', FillRoof = 'Roofs'} do
		local event = remotes:FindFirstChild(remote) :: RemoteEvent

		event.OnServerEvent:Connect(function(Player, LotName: any, Id: any, X: any, Z: any, Mirror: any, Shape: any)
			if not checkRequest(Player) or typeof(Id) ~= 'string' or not BLD_CONFIGS[category][Id] then
				return
			end

			if not isGridNumber(X) or not isGridNumber(Z) then
				return
			end

			local lot = PLT_Server:GetLot(Player, LotName)

			if not lot then
				return
			end

			local room = BLD_UTILS.FindRoom(lot, X, Z)

			if not room then
				notify(Player, 'THAT ROOM HAS A HOLE! CLOSE IT WITH WALLS!', false)
				return
			end

			placeCells(Player, lot, category, Id, merge(room, if Mirror == true then BLD_UTILS.FindRoom(lot, MAX - 1 - X, Z) else nil), getShape(Shape))
		end)
	end

	remotes.AddOpening.OnServerEvent:Connect(function(Player, Wall: any, Id: any, Mirror: any)
		if not checkRequest(Player) or typeof(Id) ~= 'string' or not BLD_CONFIGS.Openings[Id] then
			return
		end

		local lot, category = getItemLot(Player, Wall)

		if not lot or category ~= 'Walls' or Wall:GetAttribute('Id') == Id then
			return
		end

		if BLD_UTILS.GetRise(Wall) < 1 then
			notify(Player, 'DOORS AND WINDOWS NEED A FULL HEIGHT WALL!', false)
			return
		end

		local wallId = BLD_UTILS.GetMaterialId(Wall)

		if typeof(wallId) ~= 'string' or not BLD_CONFIGS.Walls[wallId] then
			return
		end

		local twinKey = if Mirror == true then mirrorEdge(Wall.Name) else nil
		local walls = BLD_UTILS.GetFolder(lot, 'Walls')

		replaceOpening(Player, lot, Wall, Id, wallId, 'Openings')
		ANL_SSignals.Track:Fire(Player, if BLD_CONFIGS.Openings[Id].Kind == 'Window' then 'WindowPlaced' else 'DoorPlaced', 1, GRD_UTILS.GetRoot(lot).Name)

		local twin = twinKey and twinKey ~= Wall.Name and walls:FindFirstChild(twinKey)
		local twinWallId = twin and BLD_UTILS.GetMaterialId(twin)

		if twin and BLD_UTILS.GetRise(twin) >= 1 and twin:GetAttribute('Id') ~= Id and typeof(twinWallId) == 'string' and BLD_CONFIGS.Walls[twinWallId] then
			replaceOpening(Player, lot, twin, Id, twinWallId, 'Openings')
		end
	end)

	remotes.Paint.OnServerEvent:Connect(function(Player, Item: any, Id: any)
		if not checkRequest(Player) or typeof(Id) ~= 'string' then
			return
		end

		local lot, category = getItemLot(Player, Item)

		if not lot or (category ~= 'Walls' and category ~= 'Floors' and category ~= 'Roofs') then
			return
		end

		if Item:GetAttribute('Category') == 'Openings' then
			local openingId = Item:GetAttribute('Id')

			if typeof(openingId) == 'string' and BLD_CONFIGS.Openings[openingId] and BLD_CONFIGS.Walls[Id] and not BLD_CONFIGS.Walls[Id].Hidden and Item:GetAttribute('WallId') ~= Id then
				replaceOpening(Player, lot, Item, openingId, Id, 'Paint')
			end

			return
		end

		if not Item:IsA('BasePart') then
			return
		end

		local config = BLD_CONFIGS[category :: string][Id]
		local oldCost = Item:GetAttribute('Cost')

		if not config or config.Hidden or Item:GetAttribute('Id') == Id or typeof(oldCost) ~= 'number' then
			return
		end

		local difference = config.Cost - oldCost

		if difference > 0 and not canAfford(Player, difference) then
			return
		end

		local piece = if category == 'Walls' then BLD_UTILS.CreateWall(lot, config, Item.Name, BLD_UTILS.GetRise(Item)) else BLD_UTILS.CreateCell(lot, category :: string, config, Item.Name)
		tag(piece, Player, category :: string, Id, config.Cost)

		if category == 'Roofs' and Item:GetAttribute('Shape') then
			piece:SetAttribute('Shape', Item:GetAttribute('Shape'))
		end

		Item:Destroy()
		piece.Parent = BLD_UTILS.GetFolder(lot, category :: string)

		if difference > 0 then
			pay(Player, difference, 'Paint')
		else
			refund(Player, -difference, 'Paint')
		end
	end)

	remotes.RoofShape.OnServerEvent:Connect(function(Player, Item: any, Shape: any)
		if not checkRequest(Player) or not BLD_UTILS.IsRoofShape(Shape) then
			return
		end

		local lot, category = getItemLot(Player, Item)

		if not lot or category ~= 'Roofs' or BLD_UTILS.GetRoofShape(Item) == Shape then
			return
		end

		for _, roof in BLD_UTILS.GetRoofGroup(lot, Item, false) do
			roof:SetAttribute('Shape', if Shape == 'Flat' then nil else Shape)
		end

		BLD_UTILS.RefreshTrims(lot)
	end)

	remotes.Tint.OnServerEvent:Connect(function(Player, Item: any, Mode: any, Index: any, Color: any)
		if not checkRequest(Player) or (Mode ~= 'Whole' and Mode ~= 'Part' and Mode ~= 'Reset') then
			return
		end

		if Mode ~= 'Reset' and typeof(Color) ~= 'Color3' then
			return
		end

		local lot, category = getItemLot(Player, Item)

		if not lot or (category ~= 'Walls' and category ~= 'Floors' and category ~= 'Roofs' and category ~= 'Furniture') then
			return
		end

		local targets = if category == 'Roofs' then BLD_UTILS.GetRoofGroup(lot, Item, false) else {Item}

		for _, target in targets do
			if Mode == 'Reset' then
				target:SetAttribute('Tint', nil)
				target:SetAttribute('Tints', nil)
			elseif Mode == 'Whole' then
				target:SetAttribute('Tint', Color)
				target:SetAttribute('Tints', nil)
			else
				local count = #BLD_UTILS.GetPaintParts(target)

				if typeof(Index) ~= 'number' or Index ~= math.floor(Index) or Index < 1 or Index > count then
					return
				end

				local map = BLD_UTILS.ParseTints(target:GetAttribute('Tints'))
				map[Index] = Color
				target:SetAttribute('Tints', BLD_UTILS.WriteTints(map))
			end

			BLD_UTILS.ApplyLook(target)
		end

		if category == 'Walls' or category == 'Roofs' then
			BLD_UTILS.RefreshTrims(lot)
		end
	end)

	remotes.Bulldoze.OnServerEvent:Connect(function(Player, Item: any)
		if not checkRequest(Player) then
			return
		end

		local lot = getItemLot(Player, Item)
		local cost = lot and Item:GetAttribute('Cost')

		if not lot or typeof(cost) ~= 'number' then
			return
		end

		Item:Destroy()
		refund(Player, cost, 'Bulldoze')
	end)
end

return BuildServiceService
