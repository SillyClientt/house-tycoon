--!strict
local BuildUtils = {}

local RPS = game:GetService('ReplicatedStorage')

--// Modules
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)

local CELL = PLT_CONFIGS.CellSize
local HALF = PLT_CONFIGS.CellSize * PLT_CONFIGS.MaxCells / 2

function BuildUtils.GetFolder(Lot: Instance, Name: string): Folder
	return (Lot:FindFirstChild('Builds') :: Folder):FindFirstChild(Name) :: Folder
end

function BuildUtils.GetStoryLot(Lot: Instance, Story: number): Instance?
	local root = GRD_UTILS.GetRoot(Lot)

	if Story == 1 then
		return root
	end

	return root:FindFirstChild('Story'..Story)
end

function BuildUtils.GetStories(Lot: Instance): {Instance}
	local stories = {}

	for story = 1, PLT_CONFIGS.MaxStories do
		local storyLot = BuildUtils.GetStoryLot(Lot, story)

		if storyLot then
			table.insert(stories, storyLot)
		end
	end

	return stories
end

function BuildUtils.GetCeiling(Lot: Instance): number
	local height = Lot:GetAttribute('Ceiling')

	return if typeof(height) == 'number' then height else BLD_CONFIGS.WallHeight
end

function BuildUtils.GetRise(Item: Instance): number
	local rise = Item:GetAttribute('Rise')

	return if typeof(rise) == 'number' then rise else 1
end

function BuildUtils.Restack(Lot: Instance)
	local root = GRD_UTILS.GetRoot(Lot)
	local base = GRD_UTILS.GetArea(root).CFrame
	local height = BuildUtils.GetCeiling(root)

	for story = 2, PLT_CONFIGS.MaxStories do
		local storyLot = root:FindFirstChild('Story'..story)

		if not storyLot then
			continue
		end

		local area = GRD_UTILS.GetArea(storyLot)
		local target = base + Vector3.new(0, height, 0)
		local shift = target.Position - area.Position

		if shift.Magnitude > 0.001 then
			area.CFrame = target

			for _, folder in (storyLot:FindFirstChild('Builds') :: Folder):GetChildren() do
				for _, item in folder:GetChildren() do
					if item:IsA('BasePart') then
						item.CFrame += shift
					elseif item:IsA('Model') then
						item:PivotTo(item:GetPivot() + shift)
					end
				end
			end
		end

		height += BuildUtils.GetCeiling(storyLot)
	end
end

function BuildUtils.GetNeighbor(Lot: Instance, Offset: number): Instance?
	return BuildUtils.GetStoryLot(Lot, GRD_UTILS.GetStory(Lot) + Offset)
end

function BuildUtils.HasHole(Lot: Instance, Key: string): boolean
	local rect = GRD_UTILS.GetCellRect(Key)

	if not rect then
		return false
	end

	for _, furniture in BuildUtils.GetFolder(Lot, 'Furniture'):GetChildren() do
		if furniture:GetAttribute('Hole') == true and BuildUtils.RectsOverlap(rect, BuildUtils.GetFurnitureRect(furniture)) then
			return true
		end
	end

	return false
end

function BuildUtils.HasWall(Lot: Instance, Key: string): boolean
	return BuildUtils.GetFolder(Lot, 'Walls'):FindFirstChild(Key) ~= nil
end

function BuildUtils.HasFloor(Lot: Instance, Key: string): boolean
	return BuildUtils.GetFolder(Lot, 'Floors'):FindFirstChild(Key) ~= nil
end

function BuildUtils.HasRoof(Lot: Instance, Key: string): boolean
	return BuildUtils.GetFolder(Lot, 'Roofs'):FindFirstChild(Key) ~= nil
end

function BuildUtils.RectsOverlap(A: {[string]: number}, B: {[string]: number}): boolean
	return A.MinX < B.MaxX - 0.05 and A.MaxX > B.MinX + 0.05 and A.MinZ < B.MaxZ - 0.05 and A.MaxZ > B.MinZ + 0.05
end

function BuildUtils.GetFurnitureRect(Furniture: Instance): {[string]: number}
	local x = Furniture:GetAttribute('LocalX') :: number
	local z = Furniture:GetAttribute('LocalZ') :: number
	local sx = Furniture:GetAttribute('SizeX') :: number
	local sz = Furniture:GetAttribute('SizeZ') :: number

	return {MinX = x - sx / 2, MaxX = x + sx / 2, MinZ = z - sz / 2, MaxZ = z + sz / 2}
end

function BuildUtils.CanPlaceWall(Lot: Instance, Key: string): boolean
	local dir, x, z = GRD_UTILS.ParseEdgeKey(Key)

	if not dir or not GRD_UTILS.EdgeInBounds(dir, x, z, GRD_UTILS.GetBounds(Lot)) or BuildUtils.HasWall(Lot, Key) then
		return false
	end

	local rect = GRD_UTILS.GetEdgeRect(Key, BLD_CONFIGS.WallThickness) :: {[string]: number}

	for _, furniture in BuildUtils.GetFolder(Lot, 'Furniture'):GetChildren() do
		if BuildUtils.RectsOverlap(rect, BuildUtils.GetFurnitureRect(furniture)) then
			return false
		end
	end

	return true
end

function BuildUtils.CanPlaceFloor(Lot: Instance, Key: string): boolean
	local x, z = GRD_UTILS.ParseCellKey(Key)

	if not x or not GRD_UTILS.CellInBounds(x, z, GRD_UTILS.GetBounds(Lot)) or BuildUtils.HasFloor(Lot, Key) then
		return false
	end

	local below = BuildUtils.GetNeighbor(Lot, -1)

	return not below or (not BuildUtils.HasRoof(below, Key) and not BuildUtils.HasHole(below, Key))
end

function BuildUtils.CanPlaceRoof(Lot: Instance, Key: string): boolean
	local x, z = GRD_UTILS.ParseCellKey(Key)

	if not x or not GRD_UTILS.CellInBounds(x, z, GRD_UTILS.GetBounds(Lot)) or BuildUtils.HasRoof(Lot, Key) or BuildUtils.HasHole(Lot, Key) then
		return false
	end

	local above = BuildUtils.GetNeighbor(Lot, 1)

	return not above or not BuildUtils.HasFloor(above, Key)
end

function BuildUtils.CanPlaceCell(Lot: Instance, Category: string, Key: string): boolean
	if Category == 'Roofs' then
		return BuildUtils.CanPlaceRoof(Lot, Key)
	end

	return BuildUtils.CanPlaceFloor(Lot, Key)
end

function BuildUtils.FindRoom(Lot: Instance, X: number, Z: number): {string}?
	return GRD_UTILS.FindRoom(function(Key)
		return BuildUtils.HasWall(Lot, Key)
	end, X, Z, GRD_UTILS.GetBounds(Lot))
end

function BuildUtils.CreatePart(Config: {[string]: any}, Size: Vector3, Placement: CFrame): Part
	local part: Part

	if Config.Placeholder then
		part = (Config.Placeholder :: Part):Clone()
	else
		part = Instance.new('Part')
		part.Material = Config.Material
		part.Color = Config.Color
	end

	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Anchored = true
	part.Size = Size
	part.CFrame = Placement

	return part
end

function BuildUtils.CreateWall(Lot: Instance, Config: {[string]: any}, Key: string, Rise: number?): Part
	local dir, x, z = GRD_UTILS.ParseEdgeKey(Key)
	local height = BuildUtils.GetCeiling(Lot) * (Rise or 1)
	local size = Vector3.new(CELL, height, BLD_CONFIGS.WallThickness)
	local wall = BuildUtils.CreatePart(Config, size, GRD_UTILS.GetEdgeCFrame(Lot, dir :: string, x, z, height))

	wall.Name = Key

	if Rise and Rise < 1 then
		wall:SetAttribute('Rise', Rise)
	end

	return wall
end

function BuildUtils.CreateFloor(Lot: Instance, Config: {[string]: any}, Key: string): Part
	local x, z = GRD_UTILS.ParseCellKey(Key)
	local size = Vector3.new(CELL, BLD_CONFIGS.FloorThickness, CELL)
	local floor = BuildUtils.CreatePart(Config, size, GRD_UTILS.GetCellCFrame(Lot, x :: number, z, BLD_CONFIGS.FloorThickness))

	floor.Name = Key

	return floor
end

function BuildUtils.GetRoofCFrame(Lot: Instance, X: number, Z: number): CFrame
	return GRD_UTILS.GetCellCFrame(Lot, X, Z, 0) * CFrame.new(0, BuildUtils.GetCeiling(Lot) + BLD_CONFIGS.RoofThickness / 2, 0)
end

function BuildUtils.CreateRoof(Lot: Instance, Config: {[string]: any}, Key: string): Part
	local x, z = GRD_UTILS.ParseCellKey(Key)
	local roof = BuildUtils.CreatePart(Config, Vector3.new(CELL, BLD_CONFIGS.RoofThickness, CELL), BuildUtils.GetRoofCFrame(Lot, x :: number, z))

	roof.Name = Key

	return roof
end

function BuildUtils.CreateCell(Lot: Instance, Category: string, Config: {[string]: any}, Key: string): Part
	if Category == 'Roofs' then
		return BuildUtils.CreateRoof(Lot, Config, Key)
	end

	return BuildUtils.CreateFloor(Lot, Config, Key)
end

local function getWallConfig(Wall: Instance): ({[string]: any}?, string?)
	local id = BuildUtils.GetMaterialId(Wall)

	return id and BLD_CONFIGS.Walls[id], id
end

type Trim = {CFrame: CFrame, Size: Vector3, Config: {[string]: any}, Look: string, Class: string?, Shape: Enum.PartType?, Color: Color3?, Plain: boolean?, Cell: string?}
type Piece = {Class: string, Size: Vector3, CFrame: CFrame, Shape: Enum.PartType?, Gold: boolean?}

local GOLD = Color3.fromRGB(240, 196, 70)

local function tintHex(Item: Instance): string
	local tint = Item:GetAttribute('Tint')

	return if typeof(tint) == 'Color3' then tint:ToHex() else ''
end

local function slope(List: {Piece}, X: number, Z: number, Y: number, Along: number, Run: number, Height: number, Dir: string)
	if Along <= 0.05 or Run <= 0.05 or Height <= 0.05 then
		return
	end

	local angle = if Dir == 'Z+' then 0 elseif Dir == 'X+' then 90 elseif Dir == 'Z-' then 180 else 270

	table.insert(List, {Class = 'WedgePart', Size = Vector3.new(Along, Height, Run), CFrame = CFrame.new(X, Y + Height / 2, Z) * CFrame.Angles(0, math.rad(angle), 0)})
end

local function corner(List: {Piece}, X: number, Z: number, Y: number, SizeX: number, SizeZ: number, Height: number, DX: number, DZ: number)
	if SizeX <= 0.05 or SizeZ <= 0.05 or Height <= 0.05 then
		return
	end

	local angle = if DX > 0 and DZ < 0 then 0 elseif DX < 0 and DZ < 0 then 90 elseif DX < 0 then 180 else 270
	local size = if angle == 90 or angle == 270 then Vector3.new(SizeZ, Height, SizeX) else Vector3.new(SizeX, Height, SizeZ)

	table.insert(List, {Class = 'CornerWedgePart', Size = size, CFrame = CFrame.new(X, Y + Height / 2, Z) * CFrame.Angles(0, math.rad(angle), 0)})
end

local function block(List: {Piece}, X: number, Z: number, Y: number, SizeX: number, Height: number, SizeZ: number, Gold: boolean?)
	if SizeX <= 0.05 or SizeZ <= 0.05 or Height <= 0.05 then
		return
	end

	table.insert(List, {Class = 'Part', Size = Vector3.new(SizeX, Height, SizeZ), CFrame = CFrame.new(X, Y + Height / 2, Z), Gold = Gold})
end

local function ring(List: {Piece}, X0: number, X1: number, Z0: number, Z1: number, Y: number, Run: number, Height: number)
	local cx, cz = (X0 + X1) / 2, (Z0 + Z1) / 2
	local w, d = X1 - X0, Z1 - Z0

	slope(List, cx, Z0 + Run / 2, Y, w - Run * 2, Run, Height, 'Z+')
	slope(List, cx, Z1 - Run / 2, Y, w - Run * 2, Run, Height, 'Z-')
	slope(List, X0 + Run / 2, cz, Y, d - Run * 2, Run, Height, 'X+')
	slope(List, X1 - Run / 2, cz, Y, d - Run * 2, Run, Height, 'X-')

	corner(List, X0 + Run / 2, Z0 + Run / 2, Y, Run, Run, Height, 1, 1)
	corner(List, X0 + Run / 2, Z1 - Run / 2, Y, Run, Run, Height, 1, -1)
	corner(List, X1 - Run / 2, Z0 + Run / 2, Y, Run, Run, Height, -1, 1)
	corner(List, X1 - Run / 2, Z1 - Run / 2, Y, Run, Run, Height, -1, -1)
end

local function hip(List: {Piece}, X0: number, X1: number, Z0: number, Z1: number, Y: number, Height: number)
	local w, d = X1 - X0, Z1 - Z0
	local run = math.min(w, d) / 2
	local cx, cz = (X0 + X1) / 2, (Z0 + Z1) / 2

	if w >= d then
		slope(List, cx, Z0 + run / 2, Y, w - d, run, Height, 'Z+')
		slope(List, cx, Z1 - run / 2, Y, w - d, run, Height, 'Z-')
	else
		slope(List, X0 + run / 2, cz, Y, d - w, run, Height, 'X+')
		slope(List, X1 - run / 2, cz, Y, d - w, run, Height, 'X-')
	end

	corner(List, X0 + run / 2, Z0 + run / 2, Y, run, run, Height, 1, 1)
	corner(List, X0 + run / 2, Z1 - run / 2, Y, run, run, Height, 1, -1)
	corner(List, X1 - run / 2, Z0 + run / 2, Y, run, run, Height, -1, 1)
	corner(List, X1 - run / 2, Z1 - run / 2, Y, run, run, Height, -1, -1)
end

local function pair(List: {Piece}, X0: number, X1: number, Z0: number, Z1: number, Y: number, RunA: number, RunB: number, HeightA: number, HeightB: number, Outward: boolean?)
	local w, d = X1 - X0, Z1 - Z0
	local cx, cz = (X0 + X1) / 2, (Z0 + Z1) / 2

	if w >= d then
		slope(List, cx, Z0 + RunA / 2, Y, w, RunA, HeightA, if Outward then 'Z-' else 'Z+')
		slope(List, cx, Z1 - RunB / 2, Y, w, RunB, HeightB, if Outward then 'Z+' else 'Z-')
	else
		slope(List, X0 + RunA / 2, cz, Y, d, RunA, HeightA, if Outward then 'X-' else 'X+')
		slope(List, X1 - RunB / 2, cz, Y, d, RunB, HeightB, if Outward then 'X+' else 'X-')
	end
end

local function ledge(List: {Piece}, X0: number, X1: number, Z0: number, Z1: number, Y: number, Height: number)
	local w, d = X1 - X0, Z1 - Z0
	local cx, cz = (X0 + X1) / 2, (Z0 + Z1) / 2
	local thick = 0.7

	block(List, cx, Z0 + thick / 2, Y, w, Height, thick)
	block(List, cx, Z1 - thick / 2, Y, w, Height, thick)
	block(List, X0 + thick / 2, cz, Y, thick, Height, d - thick * 2)
	block(List, X1 - thick / 2, cz, Y, thick, Height, d - thick * 2)
end

function BuildUtils.GetRoofPieces(MinX: number, MaxX: number, MinZ: number, MaxZ: number, Shape: string, Ceiling: number?): {Piece}
	local list = {}
	local y = (Ceiling or BLD_CONFIGS.WallHeight) + BLD_CONFIGS.RoofThickness
	local hang = BLD_CONFIGS.Overhang
	local x0, x1, z0, z1 = MinX - hang, MaxX + hang, MinZ - hang, MaxZ + hang
	local w, d = x1 - x0, z1 - z0
	local short = math.min(w, d)
	local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2

	if Shape == 'Ledge' then
		ledge(list, MinX, MaxX, MinZ, MaxZ, y, 1.6)
	elseif Shape == 'Gable' then
		local run = short / 2
		local height = math.clamp(run * 0.65, 2, 14)

		pair(list, x0, x1, z0, z1, y, run, run, height, height)
	elseif Shape == 'Hip' then
		hip(list, x0, x1, z0, z1, y, math.clamp(short / 2 * 0.65, 2, 14))
	elseif Shape == 'Slant' then
		if w >= d then
			slope(list, cx, cz, y, w, d, math.clamp(d * 0.3, 2, 10), 'Z+')
		else
			slope(list, cx, cz, y, d, w, math.clamp(w * 0.3, 2, 10), 'X+')
		end
	elseif Shape == 'Pyramid' then
		local height = math.clamp(short * 0.5, 3, 18)

		corner(list, x0 + w / 4, z0 + d / 4, y, w / 2, d / 2, height, 1, 1)
		corner(list, x0 + w / 4, z1 - d / 4, y, w / 2, d / 2, height, 1, -1)
		corner(list, x1 - w / 4, z0 + d / 4, y, w / 2, d / 2, height, -1, 1)
		corner(list, x1 - w / 4, z1 - d / 4, y, w / 2, d / 2, height, -1, -1)
	elseif Shape == 'Mansard' then
		local run = math.clamp(short * 0.18, 1.5, 4)
		local height = 4.5

		ring(list, x0, x1, z0, z1, y, run, height)
		block(list, cx, cz, y + height - 0.4, w - run * 2, 0.4, d - run * 2)
	elseif Shape == 'Gambrel' then
		local low = short * 0.18
		local high = short / 2 - low
		local lowHeight = math.clamp(short * 0.32, 2.5, 9)
		local highHeight = math.clamp(short * 0.14, 1, 5)

		pair(list, x0, x1, z0, z1, y, low, low, lowHeight, lowHeight)

		if w >= d then
			block(list, cx, cz, y, w, lowHeight, d - low * 2)
			pair(list, x0, x1, z0 + low, z1 - low, y + lowHeight, high, high, highHeight, highHeight)
		else
			block(list, cx, cz, y, w - low * 2, lowHeight, d)
			pair(list, x0 + low, x1 - low, z0, z1, y + lowHeight, high, high, highHeight, highHeight)
		end
	elseif Shape == 'Saltbox' then
		local front = short * 0.38
		local height = math.clamp(short * 0.3, 2, 12)

		pair(list, x0, x1, z0, z1, y, front, short - front, height, height)
	elseif Shape == 'Butterfly' then
		local run = short / 2
		local height = math.clamp(short * 0.18, 1.5, 6)

		pair(list, x0, x1, z0, z1, y, run, run, height, height, true)
	elseif Shape == 'Pagoda' then
		local run = short * 0.28
		local height = math.clamp(short * 0.12, 1.2, 3)
		local ix0, ix1, iz0, iz1 = x0 + run, x1 - run, z0 + run, z1 - run
		local inner = math.min(ix1 - ix0, iz1 - iz0)
		local top = math.clamp(inner * 0.6, 2, 12)

		ring(list, x0, x1, z0, z1, y, run, height)
		block(list, cx, cz, y, ix1 - ix0, height, iz1 - iz0)
		hip(list, ix0 - 0.8, ix1 + 0.8, iz0 - 0.8, iz1 + 0.8, y + height, top)

		table.insert(list, {Class = 'Part', Shape = Enum.PartType.Ball, Size = Vector3.one * 1.4, CFrame = CFrame.new(cx, y + height + top + 0.4, cz), Gold = true})
	elseif Shape == 'Dome' then
		local radius = math.max(math.min(MaxX - MinX, MaxZ - MinZ) / 2 - 0.6, 1.5)
		local steps = 8
		local last = y

		ledge(list, MinX, MaxX, MinZ, MaxZ, y, 1.2)

		for step = 0, steps - 1 do
			local angle = step / steps * math.pi / 2
			local nextAngle = (step + 1) / steps * math.pi / 2
			local size = radius * 2 * math.cos(angle)
			local top = y + 0.6 + radius * 0.9 * math.sin(nextAngle)

			table.insert(list, {Class = 'Part', Shape = Enum.PartType.Cylinder, Size = Vector3.new(math.max(top - last, 0.2), size, size), CFrame = CFrame.new(cx, (top + last) / 2, cz) * CFrame.Angles(0, 0, math.pi / 2)})
			last = top
		end

		table.insert(list, {Class = 'Part', Size = Vector3.new(0.4, 2.4, 0.4), CFrame = CFrame.new(cx, last + 1.2, cz), Gold = true})
		table.insert(list, {Class = 'Part', Shape = Enum.PartType.Ball, Size = Vector3.one * 1.2, CFrame = CFrame.new(cx, last + 0.5, cz), Gold = true})
	end

	return list
end

function BuildUtils.GetRoofShape(Roof: Instance): string
	local shape = Roof:GetAttribute('Shape')

	return if typeof(shape) == 'string' then shape else 'Flat'
end

function BuildUtils.GetRoofGroup(Lot: Instance, Roof: Instance, SameLook: boolean): {Instance}
	local folder = BuildUtils.GetFolder(Lot, 'Roofs')
	local id = Roof:GetAttribute('Id')
	local shape = BuildUtils.GetRoofShape(Roof)
	local tint = tintHex(Roof)
	local seen = {[Roof] = true}
	local queue = {Roof}
	local group = {}

	while #queue > 0 do
		local current = table.remove(queue) :: Instance
		local x, z = GRD_UTILS.ParseCellKey(current.Name)

		table.insert(group, current)

		if not x then
			continue
		end

		for _, side in {{1, 0}, {-1, 0}, {0, 1}, {0, -1}} do
			local other = folder:FindFirstChild(GRD_UTILS.CellKey(x + side[1], z + side[2]))

			if other and not seen[other] and other:GetAttribute('Id') == id and (not SameLook or (BuildUtils.GetRoofShape(other) == shape and tintHex(other) == tint)) then
				seen[other] = true
				table.insert(queue, other)
			end
		end
	end

	return group
end

local function getRects(Cells: {[string]: boolean}): {{number}}
	local list = {}
	local used = {}
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge

	for key in Cells do
		local x, z = GRD_UTILS.ParseCellKey(key)

		if x then
			minX, maxX = math.min(minX, x), math.max(maxX, x)
			minZ, maxZ = math.min(minZ, z), math.max(maxZ, z)
		end
	end

	local function free(X: number, Z: number): boolean
		local key = GRD_UTILS.CellKey(X, Z)

		return Cells[key] == true and not used[key]
	end

	for z = minZ, maxZ do
		for x = minX, maxX do
			if free(x, z) then
				local x1 = x

				while free(x1 + 1, z) do
					x1 += 1
				end

				local z1 = z

				while true do
					local full = true

					for cx = x, x1 do
						if not free(cx, z1 + 1) then
							full = false
							break
						end
					end

					if not full then
						break
					end

					z1 += 1
				end

				for cz = z, z1 do
					for cx = x, x1 do
						used[GRD_UTILS.CellKey(cx, cz)] = true
					end
				end

				table.insert(list, {x, z, x1, z1})
			end
		end
	end

	return list
end

local function getTrims(Lot: Instance): {[string]: Trim}
	local trims = {}
	local area = GRD_UTILS.GetArea(Lot).CFrame
	local thick = BLD_CONFIGS.WallThickness + 0.06
	local walls = BuildUtils.GetFolder(Lot, 'Walls'):GetChildren()
	local ceiling = BuildUtils.GetCeiling(Lot)

	table.sort(walls, function(A, B)
		return A.Name < B.Name
	end)

	for _, wall in walls do
		local dir, x, z = GRD_UTILS.ParseEdgeKey(wall.Name)
		local config, id = getWallConfig(wall)

		if not dir or not config then
			continue
		end

		local ends = if dir == 'H' then {{x, z}, {x + 1, z}} else {{x, z}, {x, z + 1}}
		local tint = wall:GetAttribute('Tint')
		local height = ceiling * BuildUtils.GetRise(wall) + 0.04

		for _, point in ends do
			local key = 'P_'..point[1]..'_'..point[2]
			local old = trims[key]

			if not old or old.Size.Y < height then
				trims[key] = {
					CFrame = area * CFrame.new(point[1] * CELL - HALF, height / 2, point[2] * CELL - HALF),
					Size = Vector3.new(thick, height, thick),
					Config = config,
					Look = (id :: string)..tintHex(wall)..'|'..height,
					Color = if typeof(tint) == 'Color3' then tint else nil
				}
			end
		end
	end

	local hang = BLD_CONFIGS.Overhang
	local lip = BLD_CONFIGS.RoofThickness * 0.6
	local y = ceiling + BLD_CONFIGS.RoofThickness - lip / 2 - 0.15
	local roofs = BuildUtils.GetFolder(Lot, 'Roofs'):GetChildren()

	for _, roof in roofs do
		local x, z = GRD_UTILS.ParseCellKey(roof.Name)
		local config = BLD_CONFIGS.Roofs[roof:GetAttribute('Id') :: any]

		if not x or not config then
			continue
		end

		local function open(DX: number, DZ: number): boolean
			return not BuildUtils.HasRoof(Lot, GRD_UTILS.CellKey(x + DX, z + DZ))
		end

		local cx = (x + 0.5) * CELL - HALF
		local cz = (z + 0.5) * CELL - HALF
		local id = roof:GetAttribute('Id') :: string
		local tint = roof:GetAttribute('Tint')
		local color = if typeof(tint) == 'Color3' then tint:Lerp(Color3.new(0, 0, 0), 0.25) else nil
		local look = id..tintHex(roof)..'|'..BuildUtils.GetCeiling(Lot)

		for _, side in {{1, 0}, {-1, 0}, {0, 1}, {0, -1}} do
			if open(side[1], side[2]) then
				local alongX = side[1] == 0
				local offset = CELL / 2 + hang / 2

				trims['E_'..roof.Name..'_'..side[1]..'_'..side[2]] = {
					CFrame = area * CFrame.new(cx + side[1] * offset, if alongX then y else y - 0.03, cz + side[2] * offset),
					Size = if alongX then Vector3.new(CELL, lip, hang) else Vector3.new(hang, lip, CELL),
					Config = config,
					Look = look,
					Color = color
				}
			end
		end

		for _, edge in {{1, 1}, {1, -1}, {-1, 1}, {-1, -1}} do
			if open(edge[1], 0) and open(0, edge[2]) then
				local offset = CELL / 2 + hang / 2

				trims['C_'..roof.Name..'_'..edge[1]..'_'..edge[2]] = {
					CFrame = area * CFrame.new(cx + edge[1] * offset, y, cz + edge[2] * offset),
					Size = Vector3.new(hang, lip, hang),
					Config = config,
					Look = look,
					Color = color
				}
			end
		end
	end

	local done: {[Instance]: boolean} = {}

	for _, roof in roofs do
		if done[roof] then
			continue
		end

		local group = BuildUtils.GetRoofGroup(Lot, roof, true)
		local shape = BuildUtils.GetRoofShape(roof)
		local config = BLD_CONFIGS.Roofs[roof:GetAttribute('Id') :: any]

		for _, member in group do
			done[member] = true
		end

		if shape == 'Flat' or not config then
			continue
		end

		local cells = {}

		for _, member in group do
			cells[member.Name] = true
		end

		local tint = roof:GetAttribute('Tint')
		local look = (roof:GetAttribute('Id') :: string)..'|'..shape..'|'..tintHex(roof)..'|'..ceiling

		for _, rect in getRects(cells) do
			local pieces = BuildUtils.GetRoofPieces(rect[1] * CELL - HALF, (rect[3] + 1) * CELL - HALF, rect[2] * CELL - HALF, (rect[4] + 1) * CELL - HALF, shape, ceiling)
			local cell = GRD_UTILS.CellKey(rect[1], rect[2])

			for index, piece in pieces do
				trims['S_'..rect[1]..'_'..rect[2]..'_'..rect[3]..'_'..rect[4]..'_'..index] = {
					CFrame = area * piece.CFrame,
					Size = piece.Size,
					Config = config,
					Look = look,
					Class = piece.Class,
					Shape = piece.Shape,
					Color = if piece.Gold then GOLD elseif typeof(tint) == 'Color3' then tint else nil,
					Plain = true,
					Cell = cell
				}
			end
		end
	end

	return trims
end

local function makeTrim(Key: string, Info: Trim): BasePart
	local trim: BasePart

	if Info.Class and Info.Class ~= 'Part' then
		trim = Instance.new(Info.Class) :: BasePart
		trim.Material = Info.Config.Material or Enum.Material.SmoothPlastic
		trim.Color = Info.Config.Color or Color3.new(1, 1, 1)
		trim.Anchored = true
		trim.Size = Info.Size
		trim.CFrame = Info.CFrame
	else
		trim = BuildUtils.CreatePart(Info.Config, Info.Size, Info.CFrame)

		if Info.Shape then
			(trim :: Part).Shape = Info.Shape
		end
	end

	trim.Name = Key
	trim.CanQuery = false
	trim.CanTouch = false

	if Info.Color then
		trim.Color = Info.Color
	elseif not Info.Plain and string.sub(Key, 1, 1) ~= 'P' then
		trim.Color = trim.Color:Lerp(Color3.new(0, 0, 0), 0.25)
	end

	if Info.Color == GOLD then
		trim.Material = Enum.Material.SmoothPlastic
		trim.Reflectance = 0.2
	end

	if Info.Cell then
		trim:SetAttribute('Cell', Info.Cell)
	end

	trim:SetAttribute('Look', Info.Look)

	return trim
end

function BuildUtils.RefreshTrims(Lot: Instance)
	local folder = BuildUtils.GetFolder(Lot, 'Trims')
	local wanted = getTrims(Lot)

	for _, trim in folder:GetChildren() do
		local info = wanted[trim.Name]

		if info and trim:GetAttribute('Look') == info.Look then
			wanted[trim.Name] = nil
		else
			trim:Destroy()
		end
	end

	for key, info in wanted do
		makeTrim(key, info).Parent = folder
	end
end

function BuildUtils.GetPaintParts(Item: Instance): {BasePart}
	if Item:IsA('BasePart') then
		return {Item}
	end

	local list = {}

	for _, part in Item:GetDescendants() do
		if part:IsA('BasePart') and part.Name ~= 'Hitbox' and part.Transparency < 0.95 then
			table.insert(list, part)
		end
	end

	return list
end

local function isClear(Part: BasePart): boolean
	return Part.Transparency > 0.25 or Part.Material == Enum.Material.Neon or Part.Material == Enum.Material.Glass
end

function BuildUtils.ParseTints(Text: any): {[number]: Color3}
	local map = {}

	if typeof(Text) ~= 'string' then
		return map
	end

	for index, hex in string.gmatch(Text, '(%d+):(%x%x%x%x%x%x)') do
		local ok, color = pcall(Color3.fromHex, hex)

		if ok then
			map[tonumber(index) :: number] = color
		end
	end

	return map
end

function BuildUtils.WriteTints(Map: {[number]: Color3}): string
	local list = {}

	for index, color in Map do
		table.insert(list, index..':'..color:ToHex())
	end

	table.sort(list)

	return table.concat(list, ';')
end

function BuildUtils.ApplyLook(Item: Instance)
	local whole = Item:GetAttribute('Tint')
	local map = BuildUtils.ParseTints(Item:GetAttribute('Tints'))

	for index, part in BuildUtils.GetPaintParts(Item) do
		local base = part:GetAttribute('BaseColor')
		local want = map[index] or (if typeof(whole) == 'Color3' and (Item:IsA('BasePart') or not isClear(part)) then whole else nil)

		if want then
			if base == nil then
				part:SetAttribute('BaseColor', part.Color)
			end

			part.Color = want
		elseif typeof(base) == 'Color3' then
			part.Color = base
			part:SetAttribute('BaseColor', nil)
		end
	end
end

function BuildUtils.GetLookData(Item: Instance): {[string]: any}?
	local data = {}
	local tint = Item:GetAttribute('Tint')
	local tints = Item:GetAttribute('Tints')
	local shape = Item:GetAttribute('Shape')

	if typeof(tint) == 'Color3' then
		data.T = tint:ToHex()
	end

	if typeof(tints) == 'string' and tints ~= '' then
		data.P = tints
	end

	if typeof(shape) == 'string' and shape ~= 'Flat' then
		data.S = shape
	end

	return if next(data) then data else nil
end

function BuildUtils.SetLookData(Item: Instance, Data: any)
	if typeof(Data) ~= 'table' then
		return
	end

	if typeof(Data.T) == 'string' then
		local ok, color = pcall(Color3.fromHex, Data.T)

		if ok then
			Item:SetAttribute('Tint', color)
		end
	end

	if typeof(Data.P) == 'string' then
		Item:SetAttribute('Tints', Data.P)
	end

	if typeof(Data.S) == 'string' and BuildUtils.IsRoofShape(Data.S) then
		Item:SetAttribute('Shape', Data.S)
	end

	BuildUtils.ApplyLook(Item)
end

function BuildUtils.IsRoofShape(Shape: any): boolean
	for _, config in BLD_CONFIGS.RoofShapes do
		if config.Id == Shape then
			return true
		end
	end

	return false
end

function BuildUtils.GetOpeningCost(Item: Instance): number
	local config = BLD_CONFIGS.Openings[Item:GetAttribute('Id') :: any]

	if Item:GetAttribute('Category') ~= 'Openings' or not config then
		return 0
	end

	return config.Cost
end

function BuildUtils.GetMaterialCost(Item: Instance): number
	return (Item:GetAttribute('Cost') or 0) - BuildUtils.GetOpeningCost(Item)
end

function BuildUtils.GetMaterialId(Item: Instance): string?
	return Item:GetAttribute('WallId') or Item:GetAttribute('Id')
end

local function decor(Opening: Model, Name: string, Size: Vector3, Placement: CFrame, Color: Color3, Material: Enum.Material?): Part
	local piece = Instance.new('Part')
	piece.Name = Name
	piece.Anchored = true
	piece.CanCollide = false
	piece.Material = Material or Enum.Material.SmoothPlastic
	piece.Color = Color
	piece.Size = Size
	piece.CFrame = Placement
	piece.Parent = Opening

	return piece
end

function BuildUtils.CreateOpening(Lot: Instance, Config: {[string]: any}, WallConfig: {[string]: any}, Key: string): Model
	local dir, x, z = GRD_UTILS.ParseEdgeKey(Key)
	local base = GRD_UTILS.GetEdgeCFrame(Lot, dir :: string, x, z, 0)
	local length = CELL
	local height = BuildUtils.GetCeiling(Lot)
	local thick = BLD_CONFIGS.WallThickness
	local white = Color3.fromRGB(255, 255, 255)

	local opening = Instance.new('Model')
	opening.Name = Key

	local top = BuildUtils.CreatePart(WallConfig, Vector3.new(length, height - Config.Top, thick), base * CFrame.new(0, (height + Config.Top) / 2, 0))
	top.Name = 'Top'
	top.Parent = opening

	if Config.Kind == 'Window' then
		local open = Config.Top - Config.Bottom
		local middle = base * CFrame.new(0, (Config.Top + Config.Bottom) / 2, 0)

		local bottom = BuildUtils.CreatePart(WallConfig, Vector3.new(length, Config.Bottom, thick), base * CFrame.new(0, Config.Bottom / 2, 0))
		bottom.Name = 'Bottom'
		bottom.Parent = opening

		local glass = decor(opening, 'Glass', Vector3.new(CELL, open, 0.2), middle, Config.Color, Enum.Material.SmoothPlastic)
		glass.CanCollide = true
		glass.Transparency = 0.5
		glass.Reflectance = 0.15

		decor(opening, 'Sill', Vector3.new(CELL, 0.25, thick + 0.4), base * CFrame.new(0, Config.Bottom + 0.12, 0), Config.Frame or white)

		if Config.Cross then
			decor(opening, 'Mullion', Vector3.new(0.2, open, 0.3), middle, Config.Frame or white)
			decor(opening, 'Mullion', Vector3.new(CELL, 0.2, 0.3), middle, Config.Frame or white)
		end

		for _, face in {-1, 1} do
			local outside = face * (thick / 2 + 0.1)

			if Config.Shutters then
				for _, side in {-1, 1} do
					decor(opening, 'Shutter', Vector3.new(0.9, open, 0.12), base * CFrame.new(side * (CELL / 2 + 0.45), (Config.Top + Config.Bottom) / 2, outside), Config.Shutters)
				end
			end

			if Config.Flowers then
				local box = base * CFrame.new(0, Config.Bottom - 0.35, face * (thick / 2 + 0.4))

				decor(opening, 'FlowerBox', Vector3.new(CELL - 0.4, 0.7, 0.7), box, Color3.fromRGB(170, 100, 60), Enum.Material.WoodPlanks)

				for index, color in {Color3.fromRGB(255, 90, 140), Color3.fromRGB(255, 214, 64), Color3.fromRGB(170, 110, 255)} do
					local bloom = decor(opening, 'Bloom', Vector3.new(0.7, 0.7, 0.7), box * CFrame.new((index - 2) * 1.1, 0.55, 0), color)
					bloom.Shape = Enum.PartType.Ball
				end
			end
		end
	else
		for _, side in {-1, 1} do
			decor(opening, 'Frame', Vector3.new(0.4, Config.Top, thick + 0.2), base * CFrame.new(side * (CELL / 2 - 0.2), Config.Top / 2, 0), Config.Frame or white).CanCollide = true
		end

		decor(opening, 'Frame', Vector3.new(CELL, 0.3, thick + 0.2), base * CFrame.new(0, Config.Top - 0.15, 0), Config.Frame or white)

		local leaf = decor(opening, 'Leaf', Vector3.new(CELL - 0.8, Config.Top - 0.4, 0.3), base * CFrame.new(0, (Config.Top - 0.4) / 2, 0), Config.Color, Config.Material)
		leaf.CanCollide = true
		leaf.Transparency = Config.Transparency or 0

		local knob = decor(opening, 'Knob', Vector3.new(0.4, 0.4, 0.4), leaf.CFrame * CFrame.new(leaf.Size.X / 2 - 0.5, 0, 0), Config.Frame or Color3.fromRGB(230, 190, 70), Enum.Material.Metal)
		knob.Shape = Enum.PartType.Ball
	end

	opening.PrimaryPart = top

	return opening
end

return BuildUtils
