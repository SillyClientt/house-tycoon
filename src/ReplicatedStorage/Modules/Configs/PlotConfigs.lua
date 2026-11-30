--!strict
local PlotConfigs = {}

PlotConfigs.CellSize = 4
PlotConfigs.MaxCells = 28
PlotConfigs.MaxStories = 3

PlotConfigs.Layout = {
	SpawnSize = 64,
	ConveyorLength = 72,
	ConveyorWidth = 24,
	BeltWidth = 10,
	ConveyorSpeed = 30,
	PlazaDepth = 28,
	RoadWidth = 18,
	SidewalkWidth = 5,
	FrontYard = 12,
	SegmentLength = 128
}

-- Bonus: extra pay for houses on that part of the street (you paid to open it)
PlotConfigs.Roads = {
	{Cost = 0, Bonus = 0},
	{Cost = 1000, Bonus = 0.1},
	{Cost = 3000, Bonus = 0.2},
	{Cost = 7500, Bonus = 0.35},
	{Cost = 15000, Bonus = 0.5}
}

PlotConfigs.Lots = {
	{Cells = 12, Cost = 0},
	{Cells = 16, Cost = 800},
	{Cells = 20, Cost = 2500},
	{Cells = 24, Cost = 6000},
	{Cells = 28, Cost = 12000}
}

return PlotConfigs
