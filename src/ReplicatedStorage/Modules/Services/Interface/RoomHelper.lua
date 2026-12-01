--!strict
-- Helps players finish a room while building:
--   * open wall ends glow red with "CLOSE THIS GAP!" until the walls make a closed room
--   * a closed room without a floor gets a FILL FLOOR button, then ADD ROOF once it is floored
local RoomHelper = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')

local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local BLD_Client = require(RPS.Modules.Services.BuildService.BuildServiceClient)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr:WaitForChild('PlayerGui')
local remotes = RPS:WaitForChild('Remotes'):WaitForChild('BuildService')

local CELL = PLT_CONFIGS.CellSize
local HALF = PLT_CONFIGS.CellSize * PLT_CONFIGS.MaxCells / 2
local GAP_COLOR = Color3.fromRGB(255, 70, 70)
local CHECK_EVERY = 0.4

-- modes where the helpers show
local SHOW_IN = {Wall = true, Floor = true, Roof = true}

type Room = {Cells: {string}, X: number, Z: number, Center: Vector3}

local markers: {BasePart} = {}
local gapLabel: BillboardGui
local roomButton: BillboardGui
local buttonRoom: {Lot: Instance, Room: Room, Category: string}? = nil
local mode = 'None'

local function point(Lot: Instance, X: number, Z: number, Y: number): Vector3
	return GRD_UTILS.ToWorld(Lot, Vector3.new(X * CELL - HALF, Y, Z * CELL - HALF)).Position
end

local function getMarker(Index: number): BasePart
	local marker = markers[Index]

	if not marker then
		marker = Instance.new('Part')
		marker.Name = 'GapMarker'
		marker.Anchored = true
		marker.CanCollide = false
		marker.CanQuery = false
		marker.CanTouch = false
		marker.CastShadow = false
		marker.Material = Enum.Material.Neon
		marker.Color = GAP_COLOR
		marker.Parent = WKS:FindFirstChild('Temp') or WKS
		markers[Index] = marker
	end

	return marker
end

local function hideMarkers(From: number)
	for index = From, #markers do
		markers[index].Transparency = 1
		markers[index].CFrame = CFrame.new(0, -500, 0)
	end
end

-- every closed room on a lot (each found once)
local function findRooms(Lot: Instance): {Room}
	local rooms: {Room} = {}
	local seen: {[string]: boolean} = {}

	for _, wall in BLD_UTILS.GetFolder(Lot, 'Walls'):GetChildren() do
		local dir, x, z = GRD_UTILS.ParseEdgeKey(wall.Name)

		if not dir then
			continue
		end

		-- the two cells either side of this wall
		local sides = if dir == 'H' then {{x, z - 1}, {x, z}} else {{x - 1, z}, {x, z}}

		for _, cell in sides do
			local key = GRD_UTILS.CellKey(cell[1], cell[2])

			if seen[key] then
				continue
			end

			seen[key] = true

			local cells = BLD_UTILS.FindRoom(Lot, cell[1], cell[2])

			if cells then
				local middle = Vector3.zero

				for _, cellKey in cells do
					seen[cellKey] = true

					local cx, cz = GRD_UTILS.ParseCellKey(cellKey)

					if cx then
						middle += GRD_UTILS.GetCellCFrame(Lot, cx, cz, 0).Position
					end
				end

				table.insert(rooms, {Cells = cells, X = cell[1], Z = cell[2], Center = middle / #cells})
			end
		end
	end

	return rooms
end

-- wall ends that touch only one wall
local function findOpenEnds(Lot: Instance): {Vector2}
	local count: {[string]: number} = {}
	local spots: {[string]: Vector2} = {}

	for _, wall in BLD_UTILS.GetFolder(Lot, 'Walls'):GetChildren() do
		local dir, x, z = GRD_UTILS.ParseEdgeKey(wall.Name)

		if not dir then
			continue
		end

		local ends = if dir == 'H' then {Vector2.new(x, z), Vector2.new(x + 1, z)} else {Vector2.new(x, z), Vector2.new(x, z + 1)}

		for _, spot in ends do
			local key = spot.X..'_'..spot.Y
			count[key] = (count[key] or 0) + 1
			spots[key] = spot
		end
	end

	local open = {}

	for key, amount in count do
		if amount == 1 then
			table.insert(open, spots[key])
		end
	end

	return open
end

-- the room search walks the whole yard, so it only runs again when something was built or smashed
local cache: {[Instance]: {Key: string, Rooms: {Room}, Open: {Vector2}}} = {}

local function getShape(Lot: Instance): ({Room}, {Vector2})
	local key = #BLD_UTILS.GetFolder(Lot, 'Walls'):GetChildren()..'_'..#BLD_UTILS.GetFolder(Lot, 'Floors'):GetChildren()..'_'..#BLD_UTILS.GetFolder(Lot, 'Roofs'):GetChildren()
	local saved = cache[Lot]

	if not saved or saved.Key ~= key then
		local rooms = findRooms(Lot)
		saved = {Key = key, Rooms = rooms, Open = if #rooms == 0 then findOpenEnds(Lot) else {}}
		cache[Lot] = saved
	end

	return saved.Rooms, saved.Open
end

local function missing(Lot: Instance, Room: Room, Category: string): number
	local count = 0

	for _, key in Room.Cells do
		if BLD_UTILS.CanPlaceCell(Lot, Category, key) then
			count += 1
		end
	end

	return count
end

local function makeBillboard(Name: string, Color: Color3, Clickable: boolean): BillboardGui
	local billboard = Instance.new('BillboardGui')
	billboard.Name = Name
	billboard.Size = UDim2.fromOffset(190, 58)
	billboard.StudsOffset = Vector3.new(0, 3, 0)
	billboard.AlwaysOnTop = true
	billboard.Active = Clickable
	billboard.ResetOnSpawn = false
	billboard.Enabled = false
	billboard.Parent = plrGui

	local body: GuiObject

	if Clickable then
		local button = Instance.new('TextButton')
		button.Name = 'Button'
		button.Text = ''
		button.AutoButtonColor = false
		body = button
	else
		body = Instance.new('Frame')
	end

	body.Size = UDim2.fromScale(1, 1)
	body.Parent = billboard
	INT_UTILS.Skin(body, Color, 14, 6)

	local text = INT_UTILS.Label(body, '', UDim2.new(1, -12, 0.8, 0), UDim2.fromScale(0.5, 0.45), 30, Color3.new(1, 1, 1), true)
	text.Name = 'Text'
	text.AnchorPoint = Vector2.new(0.5, 0.5)
	text.ZIndex = 5

	return billboard
end

local function setText(Billboard: BillboardGui, Text: string)
	local label = Billboard:FindFirstChild('Text', true) :: TextLabel?

	if label then
		label.Text = Text
	end
end

local function refresh()
	local count = 0

	if not SHOW_IN[mode] then
		hideMarkers(1)
		gapLabel.Enabled = false
		roomButton.Enabled = false
		buttonRoom = nil
		return
	end

	local showGap: Vector3? = nil
	local offer: {Lot: Instance, Room: Room, Category: string, Cost: number}? = nil

	for _, lot in PLT_Client:GetLots() do
		local walls = BLD_UTILS.GetFolder(lot, 'Walls'):GetChildren()

		if #walls == 0 then
			continue
		end

		local rooms, open = getShape(lot)

		if #rooms == 0 then
			-- no closed room yet: show where the walls are open
			local height = BLD_UTILS.GetCeiling(lot)
			local ends: {Vector3} = {}

			for _, spot in open do
				count += 1

				local marker = getMarker(count)
				local base = point(lot, spot.X, spot.Y, height / 2)

				marker.Size = Vector3.new(1.4, height + 1, 1.4)
				marker.CFrame = CFrame.new(base)
				marker.Transparency = 0.25 + math.sin(os.clock() * 6) * 0.15
				table.insert(ends, base)
			end

			-- the label sits between the two open ends closest together: that is the gap to close
			local best = if showGap then 0 else math.huge

			for i = 1, #ends do
				for j = i + 1, #ends do
					local gap = (ends[i] - ends[j]).Magnitude

					if gap < best then
						best = gap
						showGap = (ends[i] + ends[j]) / 2 + Vector3.new(0, height / 2, 0)
					end
				end
			end

			if not showGap and ends[1] then
				showGap = ends[1] + Vector3.new(0, height / 2, 0)
			end
		elseif not offer then
			-- a closed room: offer the floor first, then the roof
			for _, room in rooms do
				local floors = missing(lot, room, 'Floors')

				if floors > 0 and mode ~= 'Roof' then
					local config = BLD_CONFIGS.Floors[BLD_Client.Selected.Floors]
					offer = {Lot = lot, Room = room, Category = 'Floors', Cost = floors * (if config then config.Cost else 0)}
					break
				end

				local roofs = missing(lot, room, 'Roofs')

				if floors == 0 and roofs > 0 then
					local config = BLD_CONFIGS.Roofs[BLD_Client.Selected.Roofs]
					offer = {Lot = lot, Room = room, Category = 'Roofs', Cost = roofs * (if config then config.Cost else 0)}
					break
				end
			end
		end
	end

	hideMarkers(count + 1)

	gapLabel.Enabled = showGap ~= nil

	if showGap then
		local anchor = gapLabel.Adornee :: BasePart
		anchor.CFrame = CFrame.new(showGap)
	end

	if offer then
		local anchor = roomButton.Adornee :: BasePart
		local height = if offer.Category == 'Roofs' then BLD_UTILS.GetCeiling(offer.Lot) else 1

		anchor.CFrame = CFrame.new(offer.Room.Center + Vector3.new(0, height, 0))
		setText(roomButton, (if offer.Category == 'Roofs' then 'ADD ROOF ' else 'FILL FLOOR ')..INT_UTILS.FormatNumber(offer.Cost)..' DH')
		buttonRoom = {Lot = offer.Lot, Room = offer.Room, Category = offer.Category}
	else
		buttonRoom = nil
	end

	roomButton.Enabled = offer ~= nil
end

local function makeAnchor(Name: string): BasePart
	local part = Instance.new('Part')
	part.Name = Name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.Parent = WKS:FindFirstChild('Temp') or WKS

	return part
end

function RoomHelper:Init()
	gapLabel = makeBillboard('GapHint', GAP_COLOR, false)
	gapLabel.Adornee = makeAnchor('GapHintAnchor')
	setText(gapLabel, 'CLOSE THIS GAP!')

	roomButton = makeBillboard('RoomFill', THEME.Colors.Leaf, true)
	roomButton.Adornee = makeAnchor('RoomFillAnchor')

	local button = roomButton:FindFirstChild('Button') :: TextButton
	INT_UTILS.Bounce(button)

	button.Activated:Connect(function()
		local target = buttonRoom

		if not target then
			return
		end

		local remote = remotes:FindFirstChild(if target.Category == 'Roofs' then 'FillRoof' else 'FillRoom') :: RemoteEvent
		local id = BLD_Client.Selected[target.Category]

		remote:FireServer(GRD_UTILS.GetLotKey(target.Lot), id, target.Room.X, target.Room.Z, false, BLD_Client.Selected.Shape)
		roomButton.Enabled = false
		buttonRoom = nil
	end)

	BLD_CSignals.ModeChanged:Connect(function(Mode)
		mode = Mode
		refresh()
	end)

	task.spawn(function()
		while true do
			task.wait(CHECK_EVERY)

			if SHOW_IN[mode] then
				refresh()
			end
		end
	end)
end

return RoomHelper
