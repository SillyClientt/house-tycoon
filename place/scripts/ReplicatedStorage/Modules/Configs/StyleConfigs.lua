--!strict
local StyleConfigs = {}

StyleConfigs.Styles = {
	Japanese = {
		Order = 1,
		Name = 'Japanese',
		Colors = {Color3.fromRGB(255, 255, 255), Color3.fromRGB(220, 40, 60)},
		Walls = {'Shoji', 'DarkTimber'},
		Floors = {'Tatami', 'DarkWood'},
		Items = {'Kotatsu', 'Bonsai', 'PaperLantern'},
		Bed = 'Futon',
		Clients = {'Yuki', 'Haruto', 'Sakura', 'Ren'},
		Families = {'Tanaka', 'Sato', 'Suzuki', 'Yamamoto'},
		Outfits = {Color3.fromRGB(60, 70, 120), Color3.fromRGB(200, 60, 70), Color3.fromRGB(240, 240, 240)}
	},

	Turkish = {
		Order = 2,
		Name = 'Turkish',
		Colors = {Color3.fromRGB(227, 10, 23), Color3.fromRGB(255, 255, 255)},
		Walls = {'IznikTile', 'WhiteStone'},
		Floors = {'TurkishRug'},
		Items = {'Divan', 'TeaSet', 'MosaicLamp'},
		Bed = 'Bed',
		Clients = {'Elif', 'Mehmet', 'Zeynep', 'Emir'},
		Families = {'Yilmaz', 'Demir', 'Kaya', 'Celik'},
		Outfits = {Color3.fromRGB(180, 30, 40), Color3.fromRGB(40, 90, 170), Color3.fromRGB(230, 190, 90)}
	},

	Arab = {
		Order = 3,
		Name = 'Arab',
		Colors = {Color3.fromRGB(0, 115, 47), Color3.fromRGB(255, 255, 255)},
		Walls = {'Sandstone', 'PalmWood'},
		Floors = {'MajlisCarpet'},
		Items = {'Majlis', 'Dallah', 'Mabkhara', 'Fanoos'},
		Bed = 'Bed',
		Clients = {'Hamdan', 'Mariam', 'Rashid', 'Fatima'},
		Families = {'Al Mansoori', 'Al Shamsi', 'Al Nuaimi', 'Al Ketbi'},
		Outfits = {Color3.fromRGB(250, 250, 250), Color3.fromRGB(30, 30, 35), Color3.fromRGB(240, 235, 220)}
	},

	American = {
		Order = 4,
		Name = 'American',
		Colors = {Color3.fromRGB(60, 59, 110), Color3.fromRGB(178, 34, 52)},
		Walls = {'Siding', 'Brick'},
		Floors = {'Wood', 'Carpet'},
		Items = {'Recliner', 'Fireplace', 'Grill', 'TV'},
		Bed = 'Bed',
		Clients = {'Jake', 'Emma', 'Tyler', 'Madison'},
		Families = {'Johnson', 'Miller', 'Davis', 'Walker'},
		Outfits = {Color3.fromRGB(70, 110, 200), Color3.fromRGB(200, 60, 60), Color3.fromRGB(90, 90, 100)}
	},

	Mexican = {
		Order = 5,
		Name = 'Mexican',
		Colors = {Color3.fromRGB(0, 104, 71), Color3.fromRGB(206, 17, 38)},
		Walls = {'Adobe', 'Stucco'},
		Floors = {'Terracotta'},
		Items = {'Cactus', 'Talavera', 'Hammock'},
		Bed = 'Bed',
		Clients = {'Sofia', 'Mateo', 'Valentina', 'Diego'},
		Families = {'Garcia', 'Hernandez', 'Lopez', 'Martinez'},
		Outfits = {Color3.fromRGB(240, 120, 40), Color3.fromRGB(40, 160, 120), Color3.fromRGB(220, 50, 120)}
	},

	Scandinavian = {
		Order = 6,
		Name = 'Scandinavian',
		Colors = {Color3.fromRGB(0, 106, 167), Color3.fromRGB(254, 204, 0)},
		Walls = {'WhiteWood', 'FalunRed'},
		Floors = {'LightOak'},
		Items = {'EggChair', 'FurRug', 'Candles'},
		Bed = 'Bed',
		Clients = {'Freya', 'Lars', 'Astrid', 'Erik'},
		Families = {'Larsen', 'Andersson', 'Nilsen', 'Berg'},
		Outfits = {Color3.fromRGB(230, 230, 235), Color3.fromRGB(70, 100, 140), Color3.fromRGB(190, 60, 60)}
	},

	Chinese = {
		Order = 7,
		Name = 'Chinese',
		Colors = {Color3.fromRGB(222, 41, 16), Color3.fromRGB(255, 222, 0)},
		Walls = {'RedLacquer', 'GreyBrick'},
		Floors = {'DarkWood'},
		Items = {'FoldingScreen', 'RedLantern', 'TeaTable'},
		Bed = 'Bed',
		Clients = {'Mei', 'Wei', 'Lin', 'Jun'},
		Families = {'Wang', 'Li', 'Zhang', 'Chen'},
		Outfits = {Color3.fromRGB(200, 30, 40), Color3.fromRGB(230, 180, 40), Color3.fromRGB(40, 40, 50)}
	},

	Moroccan = {
		Order = 8,
		Name = 'Moroccan',
		Colors = {Color3.fromRGB(193, 39, 45), Color3.fromRGB(0, 98, 51)},
		Walls = {'Zellige', 'Ochre'},
		Floors = {'Mosaic', 'TurkishRug'},
		Items = {'Pouf', 'BrassLantern', 'Tagine'},
		Bed = 'Bed',
		Clients = {'Yasmine', 'Youssef', 'Amina', 'Omar'},
		Families = {'Benali', 'El Idrissi', 'Alaoui', 'Bennani'},
		Outfits = {Color3.fromRGB(40, 120, 180), Color3.fromRGB(220, 140, 40), Color3.fromRGB(150, 40, 60)}
	},

	Free = {
		Order = 99,
		Name = 'Dream',
		Hidden = true,
		Colors = {Color3.fromRGB(255, 200, 40), Color3.fromRGB(255, 255, 255)},
		Walls = {},
		Floors = {},
		Items = {},
		Bed = 'Bed',
		Clients = {'Sam', 'Noor', 'Alex', 'Layla', 'Omar', 'Mia'},
		Families = {'Happy', 'Sunny', 'Lucky', 'Starlight'},
		Outfits = {Color3.fromRGB(255, 170, 60), Color3.fromRGB(90, 170, 255), Color3.fromRGB(150, 220, 120)}
	}
}

StyleConfigs.SkinTones = {
	Color3.fromRGB(255, 220, 190),
	Color3.fromRGB(234, 190, 150),
	Color3.fromRGB(198, 145, 105),
	Color3.fromRGB(150, 100, 70),
	Color3.fromRGB(105, 70, 50)
}

return StyleConfigs
