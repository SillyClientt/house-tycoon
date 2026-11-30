--!strict
local BuildConfigs = {}

local RPS = game:GetService('ReplicatedStorage')

BuildConfigs.WallHeight = 10
BuildConfigs.WallThickness = 0.8
BuildConfigs.FloorThickness = 0.4
BuildConfigs.RoofThickness = 1
BuildConfigs.Overhang = 1.2

BuildConfigs.Ceilings = {10, 12, 14, 16}

BuildConfigs.WallRises = {
	{Rise = 1, Name = 'FULL'},
	{Rise = 0.75, Name = '3/4'},
	{Rise = 0.5, Name = 'HALF'},
	{Rise = 0.25, Name = 'LOW'}
}

-- prices raised x1.5 on 30 Nov 2026 (economy balance)
BuildConfigs.Walls = {
	Brick = {
		Order = 1,
		Name = 'Brick',
		Cost = 18,
		Placeholder = RPS.Assets.Walls.Brick
	},

	Wood = {
		Order = 2,
		Name = 'Wood',
		Cost = 12,
		Material = Enum.Material.WoodPlanks,
		Color = Color3.fromRGB(176, 118, 70)
	},

	Plaster = {
		Order = 3,
		Name = 'Plaster',
		Cost = 15,
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(245, 238, 225)
	},

	Stone = {
		Order = 4,
		Name = 'Stone',
		Cost = 24,
		Material = Enum.Material.Cobblestone,
		Color = Color3.fromRGB(150, 150, 155)
	},

	Bubblegum = {
		Order = 5,
		Name = 'Bubblegum',
		Cost = 15,
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(255, 140, 200)
	},

	Minty = {
		Order = 6,
		Name = 'Minty',
		Cost = 15,
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(130, 230, 180)
	},

	Sky = {
		Order = 7,
		Name = 'Sky',
		Cost = 15,
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(120, 190, 255)
	},

	Shoji = {
		Order = 8,
		Name = 'Shoji Paper',
		Cost = 17,
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(246, 240, 222)
	},

	DarkTimber = {
		Order = 9,
		Name = 'Dark Timber',
		Cost = 18,
		Material = Enum.Material.WoodPlanks,
		Color = Color3.fromRGB(78, 52, 38)
	},

	IznikTile = {
		Order = 10,
		Name = 'Iznik Tile',
		Cost = 23,
		Material = Enum.Material.CeramicTiles,
		Color = Color3.fromRGB(40, 110, 200)
	},

	WhiteStone = {
		Order = 11,
		Name = 'White Stone',
		Cost = 20,
		Material = Enum.Material.Limestone,
		Color = Color3.fromRGB(236, 230, 214)
	},

	Sandstone = {
		Order = 12,
		Name = 'Sandstone',
		Cost = 20,
		Material = Enum.Material.Sandstone,
		Color = Color3.fromRGB(222, 190, 138)
	},

	PalmWood = {
		Order = 13,
		Name = 'Palm Wood',
		Cost = 17,
		Material = Enum.Material.Wood,
		Color = Color3.fromRGB(160, 118, 70)
	},

	Siding = {
		Order = 14,
		Name = 'White Siding',
		Cost = 15,
		Material = Enum.Material.WoodPlanks,
		Color = Color3.fromRGB(242, 244, 248)
	},

	Adobe = {
		Order = 15,
		Name = 'Adobe Clay',
		Cost = 15,
		Material = Enum.Material.Ground,
		Color = Color3.fromRGB(200, 118, 78)
	},

	Stucco = {
		Order = 16,
		Name = 'Sunny Stucco',
		Cost = 17,
		Material = Enum.Material.Plaster,
		Color = Color3.fromRGB(252, 214, 120)
	},

	WhiteWood = {
		Order = 17,
		Name = 'Snow Wood',
		Cost = 17,
		Material = Enum.Material.WoodPlanks,
		Color = Color3.fromRGB(232, 228, 220)
	},

	FalunRed = {
		Order = 18,
		Name = 'Falun Red',
		Cost = 17,
		Material = Enum.Material.WoodPlanks,
		Color = Color3.fromRGB(150, 40, 36)
	},

	RedLacquer = {
		Order = 19,
		Name = 'Red Lacquer',
		Cost = 21,
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(185, 30, 32)
	},

	GreyBrick = {
		Order = 20,
		Name = 'Grey Brick',
		Cost = 18,
		Material = Enum.Material.Brick,
		Color = Color3.fromRGB(125, 125, 135)
	},

	Zellige = {
		Order = 21,
		Name = 'Zellige Tile',
		Cost = 23,
		Material = Enum.Material.CeramicTiles,
		Color = Color3.fromRGB(30, 140, 120)
	},

	Ochre = {
		Order = 22,
		Name = 'Ochre Clay',
		Cost = 17,
		Material = Enum.Material.Plaster,
		Color = Color3.fromRGB(212, 132, 62)
	},

	OldWall = {
		Order = 99,
		Name = 'Old Boards',
		Cost = 0,
		Material = Enum.Material.CorrodedMetal,
		Color = Color3.fromRGB(120, 105, 90),
		Hidden = true
	}
}

BuildConfigs.Floors = {
	Wood = {
		Order = 1,
		Name = 'Wood',
		Cost = 6,
		Material = Enum.Material.WoodPlanks,
		Color = Color3.fromRGB(160, 105, 62)
	},

	Tile = {
		Order = 2,
		Name = 'Tile',
		Cost = 9,
		Material = Enum.Material.Marble,
		Color = Color3.fromRGB(235, 235, 240)
	},

	Carpet = {
		Order = 3,
		Name = 'Carpet',
		Cost = 8,
		Material = Enum.Material.Fabric,
		Color = Color3.fromRGB(200, 70, 80)
	},

	Lemon = {
		Order = 4,
		Name = 'Lemon',
		Cost = 8,
		Material = Enum.Material.Fabric,
		Color = Color3.fromRGB(255, 220, 80)
	},

	Grape = {
		Order = 5,
		Name = 'Grape',
		Cost = 8,
		Material = Enum.Material.Fabric,
		Color = Color3.fromRGB(170, 120, 230)
	},

	Tatami = {
		Order = 6,
		Name = 'Tatami',
		Cost = 9,
		Material = Enum.Material.Fabric,
		Color = Color3.fromRGB(205, 196, 128)
	},

	TurkishRug = {
		Order = 7,
		Name = 'Turkish Rug',
		Cost = 11,
		Material = Enum.Material.Carpet,
		Color = Color3.fromRGB(170, 38, 48)
	},

	MajlisCarpet = {
		Order = 8,
		Name = 'Majlis Carpet',
		Cost = 11,
		Material = Enum.Material.Carpet,
		Color = Color3.fromRGB(196, 92, 40)
	},

	Terracotta = {
		Order = 9,
		Name = 'Terracotta',
		Cost = 9,
		Material = Enum.Material.CeramicTiles,
		Color = Color3.fromRGB(200, 100, 60)
	},

	LightOak = {
		Order = 10,
		Name = 'Light Oak',
		Cost = 8,
		Material = Enum.Material.WoodPlanks,
		Color = Color3.fromRGB(226, 196, 150)
	},

	DarkWood = {
		Order = 11,
		Name = 'Dark Wood',
		Cost = 9,
		Material = Enum.Material.WoodPlanks,
		Color = Color3.fromRGB(92, 56, 36)
	},

	Mosaic = {
		Order = 12,
		Name = 'Mosaic',
		Cost = 11,
		Material = Enum.Material.CeramicTiles,
		Color = Color3.fromRGB(60, 140, 170)
	},

	OldFloor = {
		Order = 99,
		Name = 'Old Floor',
		Cost = 0,
		Material = Enum.Material.Cardboard,
		Color = Color3.fromRGB(130, 115, 95),
		Hidden = true
	}
}

BuildConfigs.Roofs = {
	RedTiles = {
		Order = 1,
		Name = 'Red Tiles',
		Cost = 9,
		Material = Enum.Material.Slate,
		Color = Color3.fromRGB(200, 70, 55)
	},

	BlueTiles = {
		Order = 2,
		Name = 'Blue Tiles',
		Cost = 9,
		Material = Enum.Material.Slate,
		Color = Color3.fromRGB(70, 120, 210)
	},

	Shingles = {
		Order = 3,
		Name = 'Wood Shingles',
		Cost = 8,
		Material = Enum.Material.WoodPlanks,
		Color = Color3.fromRGB(125, 85, 55)
	},

	Thatch = {
		Order = 4,
		Name = 'Straw Thatch',
		Cost = 8,
		Material = Enum.Material.Grass,
		Color = Color3.fromRGB(215, 180, 95)
	},

	GreenTiles = {
		Order = 5,
		Name = 'Jade Tiles',
		Cost = 11,
		Material = Enum.Material.Slate,
		Color = Color3.fromRGB(60, 150, 110)
	},

	Concrete = {
		Order = 6,
		Name = 'Flat Concrete',
		Cost = 6,
		Material = Enum.Material.Concrete,
		Color = Color3.fromRGB(225, 222, 214)
	},

	Bubblegum = {
		Order = 7,
		Name = 'Bubblegum',
		Cost = 9,
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.fromRGB(255, 140, 200)
	},

	Snow = {
		Order = 8,
		Name = 'Snowy',
		Cost = 11,
		Material = Enum.Material.Snow,
		Color = Color3.fromRGB(240, 246, 255)
	},

	Gold = {
		Order = 9,
		Name = 'Golden',
		Cost = 23,
		Material = Enum.Material.Foil,
		Color = Color3.fromRGB(240, 195, 60)
	}
}

BuildConfigs.Doors = {
	Door = {
		Order = 1,
		Name = 'Wood Door',
		Cost = 45,
		Bottom = 0,
		Top = 7,
		Color = Color3.fromRGB(170, 110, 60),
		Material = Enum.Material.Wood
	},

	CottageDoor = {
		Order = 2,
		Name = 'Cottage Door',
		Cost = 53,
		Bottom = 0,
		Top = 7,
		Color = Color3.fromRGB(90, 170, 110),
		Material = Enum.Material.WoodPlanks
	},

	CandyDoor = {
		Order = 3,
		Name = 'Candy Door',
		Cost = 60,
		Bottom = 0,
		Top = 7,
		Color = Color3.fromRGB(255, 140, 200),
		Material = Enum.Material.SmoothPlastic
	},

	GlassDoor = {
		Order = 4,
		Name = 'Glass Door',
		Cost = 68,
		Bottom = 0,
		Top = 7.5,
		Color = Color3.fromRGB(170, 220, 255),
		Material = Enum.Material.SmoothPlastic,
		Transparency = 0.35
	},

	RoyalDoor = {
		Order = 5,
		Name = 'Royal Door',
		Cost = 90,
		Bottom = 0,
		Top = 8,
		Color = Color3.fromRGB(190, 40, 50),
		Material = Enum.Material.SmoothPlastic,
		Frame = Color3.fromRGB(235, 190, 70)
	}
}

BuildConfigs.Windows = {
	Window = {
		Order = 1,
		Name = 'Classic Window',
		Cost = 38,
		Bottom = 3,
		Top = 7,
		Color = Color3.fromRGB(170, 220, 255),
		Cross = true
	},

	ShutterWindow = {
		Order = 2,
		Name = 'Shutter Window',
		Cost = 53,
		Bottom = 3,
		Top = 7,
		Color = Color3.fromRGB(170, 220, 255),
		Cross = true,
		Shutters = Color3.fromRGB(80, 150, 230)
	},

	FlowerWindow = {
		Order = 3,
		Name = 'Flower Window',
		Cost = 60,
		Bottom = 3,
		Top = 7,
		Color = Color3.fromRGB(170, 220, 255),
		Cross = true,
		Flowers = true
	},

	BigWindow = {
		Order = 4,
		Name = 'Big Window',
		Cost = 60,
		Bottom = 1.5,
		Top = 8.5,
		Color = Color3.fromRGB(190, 230, 255)
	},

	ColorWindow = {
		Order = 5,
		Name = 'Colorful Window',
		Cost = 68,
		Bottom = 3,
		Top = 7.5,
		Color = Color3.fromRGB(255, 170, 220),
		Cross = true
	}
}

BuildConfigs.RoofShapes = {
	{Id = 'Flat', Name = 'FLAT'},
	{Id = 'Ledge', Name = 'FLAT LEDGE'},
	{Id = 'Gable', Name = 'GABLE'},
	{Id = 'Hip', Name = 'HIP'},
	{Id = 'Slant', Name = 'SLANTED'},
	{Id = 'Pyramid', Name = 'PYRAMID'},
	{Id = 'Mansard', Name = 'MANSARD'},
	{Id = 'Gambrel', Name = 'BARN'},
	{Id = 'Saltbox', Name = 'SALTBOX'},
	{Id = 'Butterfly', Name = 'BUTTERFLY'},
	{Id = 'Pagoda', Name = 'PAGODA'},
	{Id = 'Dome', Name = 'DOME'}
}

BuildConfigs.Palette = {
	Color3.fromRGB(255, 255, 255), Color3.fromRGB(236, 230, 214), Color3.fromRGB(196, 196, 204), Color3.fromRGB(130, 130, 142), Color3.fromRGB(70, 70, 82), Color3.fromRGB(30, 28, 36),
	Color3.fromRGB(255, 120, 120), Color3.fromRGB(230, 50, 60), Color3.fromRGB(150, 30, 40), Color3.fromRGB(255, 170, 90), Color3.fromRGB(240, 120, 40), Color3.fromRGB(170, 90, 40),
	Color3.fromRGB(255, 236, 130), Color3.fromRGB(250, 200, 50), Color3.fromRGB(200, 160, 60), Color3.fromRGB(170, 235, 140), Color3.fromRGB(80, 190, 90), Color3.fromRGB(40, 110, 60),
	Color3.fromRGB(150, 235, 220), Color3.fromRGB(40, 170, 160), Color3.fromRGB(20, 100, 100), Color3.fromRGB(150, 210, 255), Color3.fromRGB(60, 140, 230), Color3.fromRGB(30, 60, 150),
	Color3.fromRGB(210, 170, 255), Color3.fromRGB(140, 90, 220), Color3.fromRGB(80, 40, 140), Color3.fromRGB(255, 170, 220), Color3.fromRGB(230, 80, 160), Color3.fromRGB(120, 80, 60)
}

BuildConfigs.Openings = {} :: {[string]: {[string]: any}}

for kind, configs in {Door = BuildConfigs.Doors, Window = BuildConfigs.Windows} do
	for id, config in configs :: {[string]: {[string]: any}} do
		config.Kind = kind
		BuildConfigs.Openings[id] = config
	end
end

return BuildConfigs
