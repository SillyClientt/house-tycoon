local RPS = game:GetService('ReplicatedStorage')
local BU = require(RPS.Modules.Utils.BuildUtils)
local GU = require(RPS.Modules.Utils.GridUtils)
local FU = require(RPS.Modules.Utils.FurnitureUtils)
local BC = require(RPS.Modules.Configs.BuildConfigs)
local FC = require(RPS.Modules.Configs.FurnitureConfigs)
local SC = require(RPS.Modules.Configs.StyleConfigs)
local JC = require(RPS.Modules.Configs.JobConfigs)

local plot
for _, p in workspace.Plots:GetChildren() do
	if p:GetAttribute('Owner') then
		plot = p
	end
end

local lot = plot.Lots.Lot1R
local style = SC.Styles[lot:GetAttribute('JobStyle')]
local jobType = JC.Types[lot:GetAttribute('JobType')]
local uid = game.Players:GetPlayers()[1].UserId

local function tag(item, category, id, cost)
	item:SetAttribute('Owner', uid)
	item:SetAttribute('Category', category)
	item:SetAttribute('Id', id)
	item:SetAttribute('Cost', cost)
end

for _, folder in lot.Builds:GetChildren() do
	folder:ClearAllChildren()
end

local b = GU.GetBounds(lot)
local width = math.min(b.X1 - b.X0, 6)
local depth = math.ceil(jobType.Tiles / width)
local x0, z0 = b.X0, b.Z0
local wallId = style.Walls[1]
local wallConfig = BC.Walls[wallId]
local floorId = style.Floors[1]

local edges = {}
for _, line in {{x0, z0, x0 + width, z0}, {x0 + width, z0, x0 + width, z0 + depth}, {x0, z0 + depth, x0 + width, z0 + depth}, {x0, z0, x0, z0 + depth}} do
	for _, key in GU.GetLineEdges(line[1], line[2], line[3], line[4], b) do
		table.insert(edges, key)
	end
end

local doors, windows = 0, 0
for index, key in edges do
	local item
	if doors < jobType.Doors and index == 2 + doors * 3 then
		item = BU.CreateOpening(lot, BC.Openings.Door, wallConfig, key)
		tag(item, 'Openings', 'Door', wallConfig.Cost + BC.Openings.Door.Cost)
		item:SetAttribute('WallId', wallId)
		doors += 1
	elseif windows < jobType.Windows and index % 2 == 1 and index > 4 then
		item = BU.CreateOpening(lot, BC.Openings.Window, wallConfig, key)
		tag(item, 'Openings', 'Window', wallConfig.Cost + BC.Openings.Window.Cost)
		item:SetAttribute('WallId', wallId)
		windows += 1
	else
		item = BU.CreateWall(lot, wallConfig, key)
		tag(item, 'Walls', wallId, wallConfig.Cost)
	end
	item.Parent = lot.Builds.Walls
end

for x = x0, x0 + width - 1 do
	for z = z0, z0 + depth - 1 do
		local key = GU.CellKey(x, z)
		local floor = BU.CreateFloor(lot, BC.Floors[floorId], key)
		tag(floor, 'Floors', floorId, BC.Floors[floorId].Cost)
		floor.Parent = lot.Builds.Floors
	end
end

local items = string.split(lot:GetAttribute('JobItems'), ',')
table.insert(items, if style.Bed ~= 'Bed' then style.Bed else 'Bed')

local slots = {}
for x = x0, x0 + width - 1, 2 do
	for z = z0, z0 + depth - 1, 2 do
		table.insert(slots, Vector3.new((x + 1) * 4 - 20, 0, (z + 1) * 4 - 20))
	end
end

for index, id in items do
	local slot = slots[index] or slots[1]
	local model = FU.GetAsset(id):Clone()
	local sx, sz = FU.GetFootprint(id, 0)
	model:PivotTo(FU.GetCFrame(lot, slot.X, slot.Z, 0))
	tag(model, 'Furniture', id, FC.Items[id].Cost)
	model:SetAttribute('LocalX', slot.X)
	model:SetAttribute('LocalZ', slot.Z)
	model:SetAttribute('SizeX', sx)
	model:SetAttribute('SizeZ', sz)
	model.Parent = lot.Builds.Furniture
end

task.wait(0.5)
warn('BUILT', lot:GetAttribute('JobStyle'), lot:GetAttribute('JobType'), 'complete:', lot:GetAttribute('Complete'), 'value:', lot:GetAttribute('Value'), 'doors', doors, 'windows', windows)
