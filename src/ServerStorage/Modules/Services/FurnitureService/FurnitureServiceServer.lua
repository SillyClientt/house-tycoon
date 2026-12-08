--!strict
local FurnitureServiceServer = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')

--// Modules
local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local ANL_SSignals = require(SSG.Modules.Services.AnalyticsService.AnalyticsServerSignals)
local PLT_Server = require(SSG.Modules.Services.PlotService.PlotServiceServer)
local FRN_CONFIGS = require(RPS.Modules.Configs.FurnitureConfigs)
local FRN_UTILS = require(RPS.Modules.Utils.FurnitureUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local PRO_UTILS = require(RPS.Modules.Utils.ProfessionUtils)

local lastRequest: {[Player]: number} = {}

local function checkRequest(Player: Player): boolean
	local now = os.clock()

	if now - (lastRequest[Player] or 0) < 0.15 then
		return false
	end

	lastRequest[Player] = now
	return true
end

local function isValidNumber(Number: any): boolean
	return typeof(Number) == 'number' and Number == Number and math.abs(Number) < 100
end

local function notify(Player: Player, Message: string)
	RPS.Remotes.InterfaceService.Notify:FireClient(Player, Message, Color3.fromRGB(255, 90, 90), 'Error')
end

local function clearAbove(Player: Player, Lot: Instance, Furniture: Instance)
	local rect = BLD_UTILS.GetFurnitureRect(Furniture)
	local above = BLD_UTILS.GetNeighbor(Lot, 1)
	local refund = 0

	local folders = {BLD_UTILS.GetFolder(Lot, 'Roofs')}

	if above then
		table.insert(folders, BLD_UTILS.GetFolder(above, 'Floors'))
	end

	for _, folder in folders do
		for _, piece in folder:GetChildren() do
			local cell = GRD_UTILS.GetCellRect(piece.Name)

			if cell and BLD_UTILS.RectsOverlap(rect, cell) then
				refund += piece:GetAttribute('Cost') or 0
				piece:Destroy()
			end
		end
	end

	if refund > 0 then
		ECN_SSignals.Reward:Fire(Player, {Dirhams = refund, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, 'Stairs')
	end
end

local function ride(Player: Player, Lot: Instance, Furniture: Instance, Offset: number)
	local target = BLD_UTILS.GetNeighbor(Lot, Offset)
	local character = Player.Character
	local root = character and character:FindFirstChild('HumanoidRootPart') :: BasePart?

	if not target or not character or not root or not Furniture.Parent then
		return
	end

	local x = Furniture:GetAttribute('LocalX') :: number
	local z = Furniture:GetAttribute('LocalZ') :: number
	local cx, cz = GRD_UTILS.GetCellOf(x, z)

	if GRD_UTILS.GetStory(target) > 1 and not BLD_UTILS.HasFloor(target, GRD_UTILS.CellKey(cx, cz)) then
		notify(Player, 'BUILD A FLOOR UP THERE FIRST!')
		return
	end

	local spot = GRD_UTILS.ToWorld(target, Vector3.new(x, 3.5, z)).Position

	character:PivotTo(CFrame.new(spot) * root.CFrame.Rotation)
end

local function setupElevator(Lot: Instance, Furniture: Instance)
	local hitbox = Furniture:FindFirstChild('Hitbox')

	if not hitbox then
		return
	end

	for _, info in {{Name = 'Up', Offset = 1, Text = 'GO UP', Key = Enum.KeyCode.E}, {Name = 'Down', Offset = -1, Text = 'GO DOWN', Key = Enum.KeyCode.F}} do
		if not BLD_UTILS.GetNeighbor(Lot, info.Offset) then
			continue
		end

		local prompt = Instance.new('ProximityPrompt')
		prompt.Name = info.Name
		prompt.ActionText = info.Text
		prompt.ObjectText = ''
		prompt.KeyboardKeyCode = info.Key
		prompt.HoldDuration = 0.2
		prompt.MaxActivationDistance = 9
		prompt.RequiresLineOfSight = false
		prompt.Style = Enum.ProximityPromptStyle.Custom
		prompt.Parent = hitbox

		prompt.Triggered:Connect(function(Player)
			ride(Player, Lot, Furniture, info.Offset)
		end)
	end
end

function FurnitureServiceServer:Init()
	PLS.PlayerRemoving:Connect(function(Player: Player)
		lastRequest[Player] = nil
	end)

	RPS.Remotes.FurnitureService.Place.OnServerEvent:Connect(function(Player, LotName: any, Id: any, X: any, Z: any, Rotation: any, Free: any, Tint: any)
		if not checkRequest(Player) or typeof(Id) ~= 'string' or not FRN_CONFIGS.Items[Id] or not FRN_UTILS.GetAsset(Id) then
			return
		end

		if not isValidNumber(X) or not isValidNumber(Z) or not table.find({0, 1, 2, 3}, Rotation) then
			return
		end

		local lot = PLT_Server:GetLot(Player, LotName)

		if not lot then
			return
		end

		local lock = PRO_UTILS.GetLock(Player, Id)

		if lock then
			RPS.Remotes.InterfaceService.Notify:FireClient(Player, 'LOCKED! '..lock, Color3.fromRGB(255, 90, 90), 'Error')
			return
		end

		local config = FRN_CONFIGS.Items[Id]
		local sx, sz = FRN_UTILS.GetFootprint(Id, Rotation)
		local x, z = FRN_UTILS.Place(lot, X, Z, sx, sz, Free == true, Id)

		if not FRN_UTILS.CanPlace(lot, Id, x, z, Rotation) then
			RPS.Remotes.InterfaceService.Notify:FireClient(Player, 'IT DOESN\'T FIT THERE!', Color3.fromRGB(255, 90, 90), 'Error')
			return
		end

		if DAT_Server:get(Player, 'Dirhams') < config.Cost then
			RPS.Remotes.InterfaceService.Notify:FireClient(Player, 'NOT ENOUGH DIRHAMS!', Color3.fromRGB(255, 90, 90), 'Error')
			return
		end

		local furniture = FRN_UTILS.CreateModel(Id, lot)
		furniture:PivotTo(FRN_UTILS.GetCFrame(lot, Id, x, z, Rotation))

		furniture:SetAttribute('Owner', Player.UserId)
		furniture:SetAttribute('Category', 'Furniture')
		furniture:SetAttribute('Id', Id)
		furniture:SetAttribute('Cost', config.Cost)
		furniture:SetAttribute('LocalX', x)
		furniture:SetAttribute('LocalZ', z)
		furniture:SetAttribute('SizeX', sx)
		furniture:SetAttribute('SizeZ', sz)

		if config.Hole then
			furniture:SetAttribute('Hole', true)
		end

		if typeof(Tint) == 'Color3' then
			furniture:SetAttribute('Tint', Tint)
			BLD_UTILS.ApplyLook(furniture)
		end

		furniture.Parent = BLD_UTILS.GetFolder(lot, 'Furniture')

		if config.Hole then
			clearAbove(Player, lot, furniture)
		end

		if config.Elevator then
			setupElevator(lot, furniture)
		end

		ECN_SSignals.Deduct:Fire(Player, {Dirhams = config.Cost, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, 'Furniture')
		ANL_SSignals.Track:Fire(Player, 'FurniturePlaced', 1, GRD_UTILS.GetRoot(lot).Name)
	end)
end

function FurnitureServiceServer:Resize(Lot: Instance)
	for _, old in BLD_UTILS.GetFolder(Lot, 'Furniture'):GetChildren() do
		local id = old:GetAttribute('Id')

		if old:GetAttribute('Hole') ~= true or typeof(id) ~= 'string' or not FRN_UTILS.GetAsset(id) then
			continue
		end

		local furniture = FRN_UTILS.CreateModel(id, Lot)
		local height = (furniture:FindFirstChild('Hitbox') :: BasePart).Size.Y

		furniture:PivotTo(FRN_UTILS.GetBase(old :: Model) * CFrame.new(0, height / 2, 0))

		for name, value in old:GetAttributes() do
			furniture:SetAttribute(name, value)
		end

		BLD_UTILS.ApplyLook(furniture)
		old:Destroy()
		furniture.Parent = BLD_UTILS.GetFolder(Lot, 'Furniture')
		FurnitureServiceServer:Setup(Lot, furniture)
	end
end

function FurnitureServiceServer:Setup(Lot: Instance, Furniture: Instance)
	local config = FRN_CONFIGS.Items[Furniture:GetAttribute('Id')]

	if config and config.Elevator then
		setupElevator(Lot, Furniture)
	end
end

return FurnitureServiceServer
