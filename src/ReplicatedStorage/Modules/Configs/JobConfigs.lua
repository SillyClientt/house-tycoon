--!strict
local JobConfigs = {}

-- economy balance (30 Nov 2026): was 1.5 / 0.2 / rent 0.06
JobConfigs.SellMultiplier = 1.25
JobConfigs.StarPoints = 20
JobConfigs.StarMultiplier = 0.1
JobConfigs.StarBonus = 0.2
JobConfigs.FreeTileBonus = 4
JobConfigs.SafeShare = 0.7
JobConfigs.StretchShare = 1.6
JobConfigs.RentShare = 0.02
JobConfigs.RentInterval = 30

-- tenants keep paying a part of the rent while the player is away (paid once when they come back)
JobConfigs.OfflineRent = {Share = 0.25, MaxHours = 8, MinMinutes = 5}
JobConfigs.StyleShare = 0.7
JobConfigs.OfferCount = 3
JobConfigs.RejectCooldown = 0.5

JobConfigs.SleepItems = {'Bed', 'BunkBed', 'Futon', 'Hammock'}

JobConfigs.Types = {
	Hut = {
		Order = 0,
		Name = 'Mini Hut',
		Tiles = 4,
		Doors = 1,
		Windows = 0,
		Items = 0,
		Rooms = {},
		Stories = 1,
		Wishes = 0,
		Residents = 1,
		Bonus = 250,
		Level = 1,
		MinHouses = 0,
		MaxHouses = 2
	},

	Tiny = {
		Order = 1,
		Name = 'Tiny House',
		Tiles = 6,
		Doors = 1,
		Windows = 1,
		Items = 0,
		Rooms = {},
		Stories = 1,
		Wishes = 1,
		Residents = 1,
		Bonus = 250,
		Level = 1,
		MinHouses = 0
	},

	Cottage = {
		Order = 2,
		Name = 'Cottage',
		Tiles = 14,
		Doors = 1,
		Windows = 2,
		Items = 2,
		Rooms = {Bedroom = 1, Bathroom = 1},
		Stories = 1,
		Wishes = 1,
		Residents = 2,
		Bonus = 350,
		Level = 1,
		MinHouses = 1
	},

	Family = {
		Order = 3,
		Name = 'Family Home',
		Tiles = 24,
		Doors = 1,
		Windows = 3,
		Items = 3,
		Rooms = {Bedroom = 2, Bathroom = 1, Kitchen = 1},
		Stories = 1,
		Wishes = 1,
		Residents = 3,
		Bonus = 700,
		Level = 1,
		MinHouses = 2
	},

	Villa = {
		Order = 4,
		Name = 'Villa',
		Tiles = 36,
		Doors = 2,
		Windows = 4,
		Items = 3,
		Rooms = {Bedroom = 2, Bathroom = 1, Kitchen = 1, Living = 1},
		Stories = 1,
		Wishes = 2,
		Residents = 3,
		Bonus = 1300,
		Level = 2,
		MinHouses = 3
	},

	Mansion = {
		Order = 5,
		Name = 'Mansion',
		Tiles = 56,
		Doors = 2,
		Windows = 6,
		Items = 4,
		Rooms = {Bedroom = 3, Bathroom = 2, Kitchen = 1, Living = 1, Dining = 1},
		Stories = 2,
		Wishes = 2,
		Residents = 4,
		Bonus = 2800,
		Level = 3,
		MinHouses = 5
	},

	Palace = {
		Order = 6,
		Name = 'Palace',
		Tiles = 90,
		Doors = 3,
		Windows = 8,
		Items = 4,
		Rooms = {Bedroom = 4, Bathroom = 3, Kitchen = 1, Living = 1, Dining = 1, Office = 1},
		Stories = 2,
		Wishes = 3,
		Residents = 5,
		Bonus = 5500,
		Level = 4,
		MinHouses = 8
	},

	Renovation = {
		Order = 3,
		Name = 'Fixer Upper',
		Tiles = 0,
		Doors = 1,
		Windows = 2,
		Items = 1,
		Rooms = {Bedroom = 1, Bathroom = 1, Kitchen = 1},
		Stories = 1,
		Wishes = 1,
		Residents = 3,
		Bonus = 1600,
		Level = 1,
		MinHouses = 3,
		Renovation = true,
		Hidden = true
	},

	Free = {
		Order = 99,
		Name = 'Dream House',
		Tiles = 4,
		Doors = 1,
		Windows = 0,
		Items = 0,
		Rooms = {},
		Stories = 1,
		Wishes = 0,
		Residents = 3,
		Bonus = 0,
		Level = 1,
		MinHouses = 0,
		Hidden = true
	}
}

JobConfigs.Wishes = {
	SecondFloor = {Text = 'A SECOND FLOOR', MinOrder = 3},
	Office = {Text = 'A HOME OFFICE', MinOrder = 2},
	Playroom = {Text = 'A PLAYROOM', MinOrder = 2},
	Garden = {Text = 'A GARDEN WITH 3 YARD ITEMS', MinOrder = 1},
	Bright = {Text = 'A BRIGHT HOME', MinOrder = 1},
	Windows = {Text = '2 EXTRA WINDOWS', MinOrder = 1},
	Pet = {Text = 'A SPOT FOR THE PET', MinOrder = 0},
	Gym = {Text = 'A HOME GYM', MinOrder = 3},
	Laundry = {Text = 'A LAUNDRY ROOM', MinOrder = 3},
	Fancy = {Text = '3 FANCY DOORS OR WINDOWS', MinOrder = 1},
	Library = {Text = '2 BOOKSHELVES', MinOrder = 1},
	GameRoom = {Text = 'A GAME ROOM', MinOrder = 3},
	Garage = {Text = 'A GARAGE', MinOrder = 4},
	Elevator = {Text = 'AN ELEVATOR', MinOrder = 5},
	Plants = {Text = '4 PLANTS', MinOrder = 0}
}

JobConfigs.Plants = {'Plant', 'Bonsai', 'Cactus', 'Tree', 'TallPlant', 'HangingPlant', 'PalmTree', 'FlowerBed', 'Hedge', 'VegetablePatch', 'Terrarium', 'RoundBush', 'PotCactus', 'FlowerPot', 'Bamboo', 'Monstera', 'IndoorTree', 'Topiary', 'OakTree', 'CherryTree', 'BigBush', 'TulipBed', 'SunflowerBed', 'SnowTree', 'MapleTree', 'SpringBed', 'BlossomPot'}
JobConfigs.Shelves = {'Bookshelf', 'Bookcase', 'TallBookcase', 'Bookcase2', 'LibraryWall', 'TallShelf'}

JobConfigs.Aspects = {
	{Id = 'Size', Name = 'SIZE', Weight = 10},
	{Id = 'Rooms', Name = 'ROOMS', Weight = 15},
	{Id = 'Furniture', Name = 'FURNITURE', Weight = 15},
	{Id = 'Variety', Name = 'VARIETY', Weight = 10},
	{Id = 'Lighting', Name = 'LIGHTING', Weight = 10},
	{Id = 'Roof', Name = 'ROOF', Weight = 10},
	{Id = 'Openings', Name = 'DOORS & WINDOWS', Weight = 10},
	{Id = 'Style', Name = 'STYLE', Weight = 10},
	{Id = 'Extras', Name = 'EXTRAS', Weight = 10}
}

return JobConfigs
