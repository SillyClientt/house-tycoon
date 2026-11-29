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

function FurnitureUtils.Place(Lot: Instance, X: number, Z: number, SizeX: number, SizeZ: number, Free: boolean): (number, number)
	if Free then
		return math.round(X * 20) / 20, math.round(Z * 20) / 20
	end

	return FurnitureUtils.Fit(Lot, FurnitureUtils.Snap(X, SizeX), FurnitureUtils.Snap(Z, SizeZ), SizeX, SizeZ)
end

function FurnitureUtils.GetHeight(Id: string): number
	local asset = FurnitureUtils.GetAsset(Id) :: Model

	return (asset:FindFirstChild('Hitbox') :: BasePart).Size.Y
end

function FurnitureUtils.GetCFrame(Lot: Instance, Id: string, X: number, Z: number, Rotation: number): CFrame
	local base = GRD_UTILS.ToWorld(Lot, Vector3.new(X, BLD_CONFIGS.FloorThickness, Z)) * CFrame.Angles(0, math.rad(Rotation * 90), 0)

	return base * CFrame.new(0, FurnitureUtils.GetHeight(Id) / 2, 0)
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

	for _, furniture in BLD_UTILS.GetFolder(Lot, 'Furniture'):GetChildren() do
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
