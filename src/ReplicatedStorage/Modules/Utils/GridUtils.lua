--!strict
local GridUtils = {}

local RPS = game:GetService('ReplicatedStorage')

local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)

local CELL = PLT_CONFIGS.CellSize
local HALF = PLT_CONFIGS.CellSize * PLT_CONFIGS.MaxCells / 2

export type Bounds = {X0: number, X1: number, Z0: number, Z1: number}

function GridUtils.GetRoot(Lot: Instance): Instance
	if Lot:GetAttribute('Story') and Lot.Parent then
		return Lot.Parent
	end

	return Lot
end

function GridUtils.GetStory(Lot: Instance): number
	return Lot:GetAttribute('Story') or 1
end

function GridUtils.GetLotKey(Lot: Instance): string
	local story = GridUtils.GetStory(Lot)

	if story > 1 then
		return GridUtils.GetRoot(Lot).Name..'/'..story
	end

	return Lot.Name
end

function GridUtils.GetBounds(Lot: Instance): Bounds
	local level = GridUtils.GetRoot(Lot):GetAttribute('Level') or 1
	local cells = PLT_CONFIGS.Lots[level].Cells
	local x0 = (PLT_CONFIGS.MaxCells - cells) / 2

	return {X0 = x0, X1 = x0 + cells, Z0 = 0, Z1 = cells}
end

function GridUtils.GetArea(Lot: Instance): BasePart
	return Lot:FindFirstChild('Area') :: BasePart
end

function GridUtils.ToLocal(Lot: Instance, Position: Vector3): Vector3
	return GridUtils.GetArea(Lot).CFrame:PointToObjectSpace(Position)
end

function GridUtils.ToGrid(Lot: Instance, Position: Vector3): (number, number)
	local pos = GridUtils.ToLocal(Lot, Position)

	return (pos.X + HALF) / CELL, (pos.Z + HALF) / CELL
end

function GridUtils.ToPoint(Lot: Instance, Position: Vector3): (number, number)
	local gx, gz = GridUtils.ToGrid(Lot, Position)

	return math.floor(gx + 0.5), math.floor(gz + 0.5)
end

function GridUtils.ToCell(Lot: Instance, Position: Vector3): (number, number)
	local gx, gz = GridUtils.ToGrid(Lot, Position)

	return math.floor(gx), math.floor(gz)
end

function GridUtils.ToWorld(Lot: Instance, LocalPosition: Vector3): CFrame
	return GridUtils.GetArea(Lot).CFrame * CFrame.new(LocalPosition)
end

function GridUtils.EdgeKey(Dir: string, X: number, Z: number): string
	return Dir..'_'..X..'_'..Z
end

function GridUtils.ParseEdgeKey(Key: string): (string?, number, number)
	local dir, x, z = string.match(Key, '^([HV])_(%-?%d+)_(%-?%d+)$')

	if not dir then
		return nil, 0, 0
	end

	return dir, tonumber(x) :: number, tonumber(z) :: number
end

function GridUtils.CellKey(X: number, Z: number): string
	return X..'_'..Z
end

function GridUtils.ParseCellKey(Key: string): (number?, number)
	local x, z = string.match(Key, '^(%-?%d+)_(%-?%d+)$')

	if not x then
		return nil, 0
	end

	return tonumber(x) :: number, tonumber(z) :: number
end

function GridUtils.EdgeInBounds(Dir: string, X: number, Z: number, Bounds: Bounds): boolean
	if Dir == 'H' then
		return X >= Bounds.X0 and X < Bounds.X1 and Z >= Bounds.Z0 and Z <= Bounds.Z1
	end

	return X >= Bounds.X0 and X <= Bounds.X1 and Z >= Bounds.Z0 and Z < Bounds.Z1
end

function GridUtils.GetCellOf(X: number, Z: number): (number, number)
	return math.floor((X + HALF) / CELL), math.floor((Z + HALF) / CELL)
end

function GridUtils.GetCellRect(Key: string): {MinX: number, MaxX: number, MinZ: number, MaxZ: number}?
	local x, z = GridUtils.ParseCellKey(Key)

	if not x then
		return nil
	end

	return {MinX = x * CELL - HALF, MaxX = (x + 1) * CELL - HALF, MinZ = z * CELL - HALF, MaxZ = (z + 1) * CELL - HALF}
end

function GridUtils.CellInBounds(X: number, Z: number, Bounds: Bounds): boolean
	return X >= Bounds.X0 and X < Bounds.X1 and Z >= Bounds.Z0 and Z < Bounds.Z1
end

function GridUtils.GetEdgeCFrame(Lot: Instance, Dir: string, X: number, Z: number, Height: number): CFrame
	local cx = Dir == 'H' and X + 0.5 or X
	local cz = Dir == 'V' and Z + 0.5 or Z
	local cf = GridUtils.ToWorld(Lot, Vector3.new(cx * CELL - HALF, Height / 2, cz * CELL - HALF))

	if Dir == 'V' then
		return cf * CFrame.Angles(0, math.rad(90), 0)
	end

	return cf
end

function GridUtils.GetCellCFrame(Lot: Instance, X: number, Z: number, Height: number): CFrame
	return GridUtils.ToWorld(Lot, Vector3.new((X + 0.5) * CELL - HALF, Height / 2, (Z + 0.5) * CELL - HALF))
end

function GridUtils.GetEdgeRect(Key: string, Thickness: number): {MinX: number, MaxX: number, MinZ: number, MaxZ: number}?
	local dir, x, z = GridUtils.ParseEdgeKey(Key)

	if not dir then
		return nil
	end

	local px = x * CELL - HALF
	local pz = z * CELL - HALF
	local half = Thickness / 2

	if dir == 'H' then
		return {MinX = px, MaxX = px + CELL, MinZ = pz - half, MaxZ = pz + half}
	end

	return {MinX = px - half, MaxX = px + half, MinZ = pz, MaxZ = pz + CELL}
end

function GridUtils.GetLineEdges(AX: number, AZ: number, BX: number, BZ: number, Bounds: Bounds): {string}
	local edges = {}

	if math.abs(BX - AX) >= math.abs(BZ - AZ) then
		for x = math.min(AX, BX), math.max(AX, BX) - 1 do
			if GridUtils.EdgeInBounds('H', x, AZ, Bounds) then
				table.insert(edges, GridUtils.EdgeKey('H', x, AZ))
			end
		end
	else
		for z = math.min(AZ, BZ), math.max(AZ, BZ) - 1 do
			if GridUtils.EdgeInBounds('V', AX, z, Bounds) then
				table.insert(edges, GridUtils.EdgeKey('V', AX, z))
			end
		end
	end

	return edges
end

-- how square a drag must be to build a whole room instead of one straight wall
local ROOM_SHAPE = 0.3

-- a straight drag gives one wall line; a corner-to-corner drag gives the 4 walls of a closed room
function GridUtils.GetWallEdges(AX: number, AZ: number, BX: number, BZ: number, Bounds: Bounds): ({string}, boolean)
	local width = math.abs(BX - AX)
	local depth = math.abs(BZ - AZ)

	if math.min(width, depth) < 1 or math.min(width, depth) / math.max(width, depth) < ROOM_SHAPE then
		return GridUtils.GetLineEdges(AX, AZ, BX, BZ, Bounds), false
	end

	local edges = {}

	for _, z in {AZ, BZ} do
		for x = math.min(AX, BX), math.max(AX, BX) - 1 do
			if GridUtils.EdgeInBounds('H', x, z, Bounds) then
				table.insert(edges, GridUtils.EdgeKey('H', x, z))
			end
		end
	end

	for _, x in {AX, BX} do
		for z = math.min(AZ, BZ), math.max(AZ, BZ) - 1 do
			if GridUtils.EdgeInBounds('V', x, z, Bounds) then
				table.insert(edges, GridUtils.EdgeKey('V', x, z))
			end
		end
	end

	return edges, true
end

function GridUtils.GetRectCells(AX: number, AZ: number, BX: number, BZ: number, Bounds: Bounds): {string}
	local cells = {}

	for x = math.min(AX, BX), math.max(AX, BX) do
		for z = math.min(AZ, BZ), math.max(AZ, BZ) do
			if GridUtils.CellInBounds(x, z, Bounds) then
				table.insert(cells, GridUtils.CellKey(x, z))
			end
		end
	end

	return cells
end

function GridUtils.FindRoom(HasWall: (Key: string) -> boolean, StartX: number, StartZ: number, Bounds: Bounds): {string}?
	if not GridUtils.CellInBounds(StartX, StartZ, Bounds) then
		return nil
	end

	local seen = {[GridUtils.CellKey(StartX, StartZ)] = true}
	local queue = {{StartX, StartZ}}
	local cells = {}

	while #queue > 0 do
		local cell = table.remove(queue) :: {number}
		local x, z = cell[1], cell[2]

		table.insert(cells, GridUtils.CellKey(x, z))

		local steps = {
			{x + 1, z, GridUtils.EdgeKey('V', x + 1, z)},
			{x - 1, z, GridUtils.EdgeKey('V', x, z)},
			{x, z + 1, GridUtils.EdgeKey('H', x, z + 1)},
			{x, z - 1, GridUtils.EdgeKey('H', x, z)}
		}

		for _, step in steps do
			local nx, nz, edge = step[1] :: number, step[2] :: number, step[3] :: string
			local key = GridUtils.CellKey(nx, nz)

			if HasWall(edge) or seen[key] then
				continue
			end

			if not GridUtils.CellInBounds(nx, nz, Bounds) then
				return nil
			end

			seen[key] = true
			table.insert(queue, {nx, nz})
		end
	end

	return cells
end

return GridUtils
