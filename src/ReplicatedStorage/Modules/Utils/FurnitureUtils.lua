--!strict
local FurnitureUtils = {}

local RPS = game:GetService('ReplicatedStorage')

local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local FRN_CONFIGS = require(RPS.Modules.Configs.FurnitureConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)

local CELL = PLT_CONFIGS.CellSize
local HALF = PLT_CONFIGS.CellSize * PLT_CONFIGS.MaxCells / 2

function FurnitureUtils.GetAsset(Id: string): Model?
	return RPS.Assets.Furniture:FindFirstChild(Id) :: Model?
end

local function stretchPart(Base: CFrame, Part: BasePart, Scale: number)
	local relative = Base:ToObjectSpace(Part.CFrame)
	local position = relative.Position
	local rotation = relative.Rotation
	local up = rotation:VectorToObjectSpace(Vector3.yAxis)
	local size = Part.Size

	if Part:IsA('Part') and Part.Shape == Enum.PartType.Ball then
		Part.CFrame = Base * CFrame.new(position.X, position.Y * Scale, position.Z) * rotation
		return
	end

	for _, axis in {'X', 'Y', 'Z'} do
		if math.abs((up :: any)[axis]) > 0.99 then
			local grown = Vector3.new(if axis == 'X' then size.X * Scale else size.X, if axis == 'Y' then size.Y * Scale else size.Y, if axis == 'Z' then size.Z * Scale else size.Z)

			Part.Size = grown
			Part.CFrame = Base * CFrame.new(position.X, position.Y * Scale, position.Z) * rotation
			return
		end
	end

	local long = if size.X >= size.Y and size.X >= size.Z then Vector3.xAxis elseif size.Y >= size.Z then Vector3.yAxis else Vector3.zAxis
	local length = long:Dot(size)
	local along = rotation:VectorToWorldSpace(long)
	local first = position - along * length / 2
	local second = position + along * length / 2
	local newFirst = Vector3.new(first.X, first.Y * Scale, first.Z)
	local newSecond = Vector3.new(second.X, second.Y * Scale, second.Z)
	local direction = (newSecond - newFirst).Unit
	local turn = along:Cross(direction)
	local spin = if turn.Magnitude > 1e-6 then CFrame.fromAxisAngle(turn.Unit, math.acos(math.clamp(along:Dot(direction), -1, 1))) else CFrame.new()

	Part.Size = size + long * ((newSecond - newFirst).Magnitude - length)
	Part.CFrame = Base * CFrame.new((newFirst + newSecond) / 2) * spin * rotation
end

function FurnitureUtils.Stretch(Model: Model, Height: number)
	local hitbox = Model:FindFirstChild('Hitbox') :: BasePart
	local scale = Height / hitbox.Size.Y

	if math.abs(scale - 1) < 0.001 then
		return
	end

	local base = hitbox.CFrame * CFrame.new(0, -hitbox.Size.Y / 2, 0)

	for _, part in Model:GetDescendants() do
		if part:IsA('BasePart') then
			stretchPart(base, part, scale)
		end
	end
end

local function isStep(Part: BasePart): boolean
	if Part:IsA('WedgePart') or Part:IsA('TrussPart') then
		return true
	end

	local up = Part.CFrame:VectorToObjectSpace(Vector3.yAxis)

	for _, axis in {'X', 'Y', 'Z'} do
		if math.abs((up :: any)[axis]) > 0.99 then
			return (Part.Size :: any)[axis] <= 2.5
		end
	end

	return false
end

function FurnitureUtils.SoftenStairs(Model: Model)
	for _, part in Model:GetDescendants() do
		if part:IsA('BasePart') and part.CanCollide and not isStep(part) then
			part.CanCollide = false
		end
	end
end

function FurnitureUtils.CreateModel(Id: string, Lot: Instance?): Model
	local model = (FurnitureUtils.GetAsset(Id) :: Model):Clone()
	local config = FRN_CONFIGS.Items[Id]

	if config and config.Hole then
		if Lot then
			FurnitureUtils.Stretch(model, BLD_UTILS.GetCeiling(Lot))
		end

		FurnitureUtils.SoftenStairs(model)
	end

	return model
end

function FurnitureUtils.GetFootprint(Id: string, Rotation: number): (number, number)
	local asset = FurnitureUtils.GetAsset(Id) :: Model
	local hitbox = asset:FindFirstChild('Hitbox') :: BasePart

	if Rotation % 2 == 1 then
		return hitbox.Size.Z, hitbox.Size.X
	end

	return hitbox.Size.X, hitbox.Size.Z
end

function FurnitureUtils.Snap(Value: number, Size: number): number
	return math.floor(Value - Size / 2 + 0.5) + Size / 2
end

function FurnitureUtils.Fit(Lot: Instance, X: number, Z: number, SizeX: number, SizeZ: number): (number, number)
	local x, z = X, Z

	for _ = 1, 2 do
		for _, wall in BLD_UTILS.GetFolder(Lot, 'Walls'):GetChildren() do
			local dir = GRD_UTILS.ParseEdgeKey(wall.Name)
			local wallRect = GRD_UTILS.GetEdgeRect(wall.Name, BLD_CONFIGS.WallThickness)
			local rect = {MinX = x - SizeX / 2, MaxX = x + SizeX / 2, MinZ = z - SizeZ / 2, MaxZ = z + SizeZ / 2}

			if not wallRect or not BLD_UTILS.RectsOverlap(rect, wallRect) then
				continue
			end

			if dir == 'H' then
				local up = wallRect.MaxZ - rect.MinZ
				local down = rect.MaxZ - wallRect.MinZ

				if math.min(up, down) <= 1 then
					z += if up < down then up else -down
				end
			else
				local right = wallRect.MaxX - rect.MinX
				local left = rect.MaxX - wallRect.MinX

				if math.min(right, left) <= 1 then
					x += if right < left then right else -left
				end
			end
		end
	end

	return x, z
end

function FurnitureUtils.GetHeight(Id: string): number
	local asset = FurnitureUtils.GetAsset(Id) :: Model

	return (asset:FindFirstChild('Hitbox') :: BasePart).Size.Y
end

-- rugs, mats and other things that lie flat on the floor
local FLAT_HEIGHT = 0.6

function FurnitureUtils.IsFlat(Id: string?): boolean
	if typeof(Id) ~= 'string' or not FurnitureUtils.GetAsset(Id) then
		return false
	end

	local config = FRN_CONFIGS.Items[Id]

	if config and config.Hole then
		return false
	end

	-- every rug counts (their hitboxes are up to 1 stud tall), plus anything really thin
	local name = if config then string.upper(config.Name) else ''

	return string.find(name, 'RUG') ~= nil or string.find(Id, 'Rug') ~= nil or FurnitureUtils.GetHeight(Id) <= FLAT_HEIGHT
end

-- a rug dropped close to another rug slides over so they touch, and lines up with it
local RUG_REACH = 0.4

local function snapToRugs(Lot: Instance, X: number, Z: number, SizeX: number, SizeZ: number): (number, number)
	local x, z = X, Z
	-- how close counts as "next to it": 40% of the rug's short side (at least 1.2 studs)
	local reach = math.max(1.2, math.min(SizeX, SizeZ) * RUG_REACH)

	for _, other in BLD_UTILS.GetFolder(Lot, 'Furniture'):GetChildren() do
		if not FurnitureUtils.IsFlat(other:GetAttribute('Id')) then
			continue
		end

		local rect = BLD_UTILS.GetFurnitureRect(other)
		local sideBySideX = z - SizeZ / 2 < rect.MaxZ + reach and z + SizeZ / 2 > rect.MinZ - reach
		local sideBySideZ = x - SizeX / 2 < rect.MaxX + reach and x + SizeX / 2 > rect.MinX - reach

		if sideBySideX then
			local gapRight = (x - SizeX / 2) - rect.MaxX
			local gapLeft = rect.MinX - (x + SizeX / 2)

			if math.abs(gapRight) <= reach then
				x = rect.MaxX + SizeX / 2
			elseif math.abs(gapLeft) <= reach then
				x = rect.MinX - SizeX / 2
			end

			-- line the row up too
			if math.abs((z - SizeZ / 2) - rect.MinZ) <= reach then
				z = rect.MinZ + SizeZ / 2
			end
		end

		if sideBySideZ then
			local gapUp = (z - SizeZ / 2) - rect.MaxZ
			local gapDown = rect.MinZ - (z + SizeZ / 2)

			if math.abs(gapUp) <= reach then
				z = rect.MaxZ + SizeZ / 2
			elseif math.abs(gapDown) <= reach then
				z = rect.MinZ - SizeZ / 2
			end

			if math.abs((x - SizeX / 2) - rect.MinX) <= reach then
				x = rect.MinX + SizeX / 2
			end
		end
	end

	return x, z
end

function FurnitureUtils.Place(Lot: Instance, X: number, Z: number, SizeX: number, SizeZ: number, Free: boolean, Id: string?): (number, number)
	if Free then
		return math.round(X * 20) / 20, math.round(Z * 20) / 20
	end

	local x, z = FurnitureUtils.Fit(Lot, FurnitureUtils.Snap(X, SizeX), FurnitureUtils.Snap(Z, SizeZ), SizeX, SizeZ)

	if FurnitureUtils.IsFlat(Id) then
		x, z = snapToRugs(Lot, x, z, SizeX, SizeZ)
	end

	return x, z
end

function FurnitureUtils.GetCFrame(Lot: Instance, Id: string, X: number, Z: number, Rotation: number): CFrame
	local base = GRD_UTILS.ToWorld(Lot, Vector3.new(X, BLD_CONFIGS.FloorThickness, Z)) * CFrame.Angles(0, math.rad(Rotation * 90), 0)

	local config = FRN_CONFIGS.Items[Id]
	local height = if config and config.Hole then BLD_UTILS.GetCeiling(Lot) else FurnitureUtils.GetHeight(Id)

	return base * CFrame.new(0, height / 2, 0)
end

function FurnitureUtils.GetBase(Furniture: Model): CFrame
	local hitbox = Furniture:FindFirstChild('Hitbox') :: BasePart

	return hitbox.CFrame * CFrame.new(0, -hitbox.Size.Y / 2, 0)
end

function FurnitureUtils.CanPlace(Lot: Instance, Id: string, X: number, Z: number, Rotation: number): boolean
	local sx, sz = FurnitureUtils.GetFootprint(Id, Rotation)
	local bounds = GRD_UTILS.GetBounds(Lot)
	local rect = {MinX = X - sx / 2, MaxX = X + sx / 2, MinZ = Z - sz / 2, MaxZ = Z + sz / 2}

	if rect.MinX < bounds.X0 * CELL - HALF or rect.MaxX > bounds.X1 * CELL - HALF then
		return false
	end

	if rect.MinZ < bounds.Z0 * CELL - HALF or rect.MaxZ > bounds.Z1 * CELL - HALF then
		return false
	end

	local config = FRN_CONFIGS.Items[Id]
	local story = GRD_UTILS.GetStory(Lot)

	if config and config.Hole and not BLD_UTILS.GetNeighbor(Lot, 1) then
		return false
	end

	if story > 1 then
		local x0, z0 = GRD_UTILS.GetCellOf(rect.MinX + 0.05, rect.MinZ + 0.05)
		local x1, z1 = GRD_UTILS.GetCellOf(rect.MaxX - 0.05, rect.MaxZ - 0.05)

		for x = x0, x1 do
			for z = z0, z1 do
				if not BLD_UTILS.HasFloor(Lot, GRD_UTILS.CellKey(x, z)) then
					return false
				end
			end
		end
	end

	-- a rug can go under furniture and furniture can stand on a rug; two rugs still can't overlap
	local flat = FurnitureUtils.IsFlat(Id)

	for _, furniture in BLD_UTILS.GetFolder(Lot, 'Furniture'):GetChildren() do
		if flat ~= FurnitureUtils.IsFlat(furniture:GetAttribute('Id')) then
			continue
		end

		if BLD_UTILS.RectsOverlap(rect, BLD_UTILS.GetFurnitureRect(furniture)) then
			return false
		end
	end

	local above = BLD_UTILS.GetNeighbor(Lot, 1)

	if config and config.Hole and above then
		for _, furniture in BLD_UTILS.GetFolder(above, 'Furniture'):GetChildren() do
			if BLD_UTILS.RectsOverlap(rect, BLD_UTILS.GetFurnitureRect(furniture)) then
				return false
			end
		end
	end

	for _, wall in BLD_UTILS.GetFolder(Lot, 'Walls'):GetChildren() do
		local wallRect = GRD_UTILS.GetEdgeRect(wall.Name, BLD_CONFIGS.WallThickness)

		if wallRect and BLD_UTILS.RectsOverlap(rect, wallRect) then
			return false
		end
	end

	return true
end

return FurnitureUtils
