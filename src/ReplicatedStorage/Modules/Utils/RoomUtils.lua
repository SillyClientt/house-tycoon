--!strict
local RoomUtils = {}

local RPS = game:GetService('ReplicatedStorage')

--// Modules
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local RMS_CONFIGS = require(RPS.Modules.Configs.RoomConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local FRN_UTILS = require(RPS.Modules.Utils.FurnitureUtils)

local CELL = PLT_CONFIGS.CellSize
local HALF = PLT_CONFIGS.CellSize * PLT_CONFIGS.MaxCells / 2

export type Source = {X: number, Z: number, Range: number, Strength: number}

export type Room = {
	Cells: {string},
	Enclosed: boolean,
	Kind: string?,
	Items: {string},
	Doors: number,
	Windows: number,
	Story: number,
	Sources: {Source}
}

local SIDES = {
	{DX = 1, DZ = 0, Dir = 'V', EX = 1, EZ = 0},
	{DX = -1, DZ = 0, Dir = 'V', EX = 0, EZ = 0},
	{DX = 0, DZ = 1, Dir = 'H', EX = 0, EZ = 1},
	{DX = 0, DZ = -1, Dir = 'H', EX = 0, EZ = 0}
}

local kindOf: {[string]: string} = {}
local kindNames: {[string]: string} = {}
local lightRanges: {[string]: number} = {}

for _, kind in RMS_CONFIGS.Kinds do
	kindNames[kind.Id] = kind.Name

	for _, id in kind.Items do
		kindOf[id] = kind.Id
	end
end

function RoomUtils.GetKindOf(Id: string): string?
	return kindOf[Id]
end

function RoomUtils.GetKindName(Kind: string): string
	return kindNames[Kind] or Kind
end

function RoomUtils.GetLightRange(Id: string): number
	local cached = lightRanges[Id]

	if cached then
		return cached
	end

	local range = 0
	local asset = FRN_UTILS.GetAsset(Id)

	if asset then
		for _, light in asset:GetDescendants() do
			if light:IsA('PointLight') or light:IsA('SpotLight') or light:IsA('SurfaceLight') then
				range = math.max(range, light.Range)
			end
		end
	end

	lightRanges[Id] = range / CELL

	return range / CELL
end

local function getOpeningKind(Lot: Instance, Key: string): string?
	local wall = BLD_UTILS.GetFolder(Lot, 'Walls'):FindFirstChild(Key)

	if not wall or wall:GetAttribute('Category') ~= 'Openings' then
		return nil
	end

	local config = BLD_CONFIGS.Openings[wall:GetAttribute('Id') :: any]

	return config and config.Kind
end

local function classify(Items: {string}): string?
	local counts: {[string]: number} = {}

	for _, id in Items do
		local kind = kindOf[id]

		if kind then
			counts[kind] = (counts[kind] or 0) + 1
		end
	end

	local best, most = nil, 0

	for _, kind in RMS_CONFIGS.Kinds do
		local count = counts[kind.Id] or 0

		if count > most then
			best, most = kind.Id, count
		end
	end

	return best
end

function RoomUtils.GetRooms(Lot: Instance): ({Room}, {[string]: Room})
	local floors: {[string]: boolean} = {}
	local below = BLD_UTILS.GetNeighbor(Lot, -1)
	local story = GRD_UTILS.GetStory(Lot)
	local cellRoom: {[string]: Room} = {}
	local rooms: {Room} = {}

	for _, floor in BLD_UTILS.GetFolder(Lot, 'Floors'):GetChildren() do
		floors[floor.Name] = true
	end

	for key in floors do
		if cellRoom[key] then
			continue
		end

		local room: Room = {Cells = {}, Enclosed = true, Kind = nil, Items = {}, Doors = 0, Windows = 0, Story = story, Sources = {}}
		local queue = {key}

		cellRoom[key] = room

		while #queue > 0 do
			local current = table.remove(queue) :: string
			local cx, z = GRD_UTILS.ParseCellKey(current)
			local x = cx :: number

			table.insert(room.Cells, current)

			for _, side in SIDES do
				local edge = GRD_UTILS.EdgeKey(side.Dir, x + side.EX, z + side.EZ)
				local nextKey = GRD_UTILS.CellKey(x + side.DX, z + side.DZ)

				if BLD_UTILS.HasWall(Lot, edge) then
					local kind = getOpeningKind(Lot, edge)
					local spot = {X = x + 0.5 + side.DX * 0.5, Z = z + 0.5 + side.DZ * 0.5}

					if kind == 'Door' then
						room.Doors += 1
						table.insert(room.Sources, {X = spot.X, Z = spot.Z, Range = RMS_CONFIGS.DoorRange, Strength = RMS_CONFIGS.DoorStrength})
					elseif kind == 'Window' then
						room.Windows += 1
						table.insert(room.Sources, {X = spot.X, Z = spot.Z, Range = RMS_CONFIGS.WindowRange, Strength = RMS_CONFIGS.WindowStrength})
					end
				elseif floors[nextKey] then
					if not cellRoom[nextKey] then
						cellRoom[nextKey] = room
						table.insert(queue, nextKey)
					end
				elseif not (below and BLD_UTILS.HasHole(below, nextKey)) then
					room.Enclosed = false
				end
			end
		end

		table.insert(rooms, room)
	end

	for _, furniture in BLD_UTILS.GetFolder(Lot, 'Furniture'):GetChildren() do
		local id = furniture:GetAttribute('Id')
		local localX = furniture:GetAttribute('LocalX') or 0
		local localZ = furniture:GetAttribute('LocalZ') or 0
		local x, z = GRD_UTILS.GetCellOf(localX, localZ)
		local room = cellRoom[GRD_UTILS.CellKey(x, z)]

		if room and typeof(id) == 'string' then
			table.insert(room.Items, id)

			local range = RoomUtils.GetLightRange(id)

			if range > 0 then
				table.insert(room.Sources, {X = (localX + HALF) / CELL, Z = (localZ + HALF) / CELL, Range = range, Strength = 1})
			end
		end
	end

	for _, room in rooms do
		room.Kind = classify(room.Items)
	end

	return rooms, cellRoom
end

function RoomUtils.GetLighting(Lot: Instance, Rooms: {Room}): {[string]: number}
	local light: {[string]: number} = {}
	local above = BLD_UTILS.GetNeighbor(Lot, 1)

	for _, room in Rooms do
		for _, key in room.Cells do
			local x, z = GRD_UTILS.ParseCellKey(key)
			local covered = BLD_UTILS.HasRoof(Lot, key) or (above ~= nil and BLD_UTILS.HasFloor(above, key))
			local value = if covered then RMS_CONFIGS.Ambient else 1

			for _, source in room.Sources do
				local distance = math.sqrt(((x :: number) + 0.5 - source.X) ^ 2 + (z + 0.5 - source.Z) ^ 2)

				value += math.max(0, 1 - distance / source.Range) * source.Strength
			end

			light[key] = math.min(value, 1)
		end
	end

	return light
end

return RoomUtils
