--!strict
local RPS = game:GetService('ReplicatedStorage')

local BuildingConfigs = {
	PivotsToBuildings = {
		Treasury = 'Treasury',
		
		Farm1 = 'Farm',
		Farm2 = 'Farm',
		Granary = 'Granary',
		
		Housing1 = 'Housing',
		Housing2 = 'Housing',
		Housing3 = 'Housing',
		
		Barracks = 'Barracks',
		Market = 'Market',
		Wall = 'Wall',
		Guildhouse = 'Guildhouse',
	},
	
	Buildings = {
		Treasury = {
			[1] = {
				Model = RPS.Assets.Models.Buildings.Treasury
			},
		},
		
		Farm = {
			[0] = {
				Model = RPS.Assets.Models.Buildings.FarmBeforeConstruction
			},

			[1] = {
				Model = RPS.Assets.Models.Buildings.Farm,
				Constructing = RPS.Assets.Models.Buildings.Farm,
				Tax = 16
			}
		},
		
		Granary = {
			[0] = {
				Model = RPS.Assets.Models.Buildings.GranaryBeforeConstruction
			},

			[1] = {
				Model = RPS.Assets.Models.Buildings.Granary,
				Constructing = RPS.Assets.Models.Buildings.Granary
			}
		},
		
		Housing = {
			[0] = {
				Model = RPS.Assets.Models.Buildings.HousingBeforeConstruction,
				Population = 0,
				Clothes = 'Beggar',
				Tax = 1,
				Timer = 3
			},

			[1] = {
				Model = RPS.Assets.Models.Buildings.Housing1,
				Constructing = RPS.Assets.Models.Buildings.Housing1Constructing,
				Population = 3,
				Clothes = 'Beggar',
				Tax = 1,
				Timer = 3,
				ConstructionTime = 10,
				Cost = 60
			},
			
			[2] = {
				Model = RPS.Assets.Models.Buildings.Housing2,
				Constructing = RPS.Assets.Models.Buildings.Housing1,
				Population = 6,
				Clothes = 'Beggar',
				Tax = 1,
				Timer = 3,
				ConstructionTime = 1,
				Cost = 120
			},
			
			[3] = {
				Model = RPS.Assets.Models.Buildings.Housing3,
				Constructing = RPS.Assets.Models.Buildings.Housing2,
				Population = 9,
				Clothes = 'Beggar',
				Tax = 1,
				Timer = 3,
				ConstructionTime = 1,
				Cost = 200
			},
			
			[4] = {
				Model = RPS.Assets.Models.Buildings.Housing4,
				Constructing = RPS.Assets.Models.Buildings.Housing3,
				Population = 12,
				Clothes = 'Beggar',
				Tax = 1,
				Timer = 3,
				ConstructionTime = 1,
				Cost = 300
			},

			[5] = {
				Model = RPS.Assets.Models.Buildings.Housing4,
				Constructing = RPS.Assets.Models.Buildings.Housing4,
				Population = 12,
				Clothes = 'Peasant',
				Tax = 3,
				Timer = 3,
				ConstructionTime = 1,
				Cost = 1000
			},

			[6] = {
				Model = RPS.Assets.Models.Buildings.Housing4,
				Constructing = RPS.Assets.Models.Buildings.Housing4,
				Population = 12,
				Clothes = 'Villager',
				Tax = 5,
				Timer = 3,
				ConstructionTime = 1,
				Cost = 2400
			},

			[7] = {
				Model = RPS.Assets.Models.Buildings.Housing4,
				Constructing = RPS.Assets.Models.Buildings.Housing4,
				Population = 12,
				Clothes = 'Townsfolk',
				Tax = 8,
				Timer = 3,
				ConstructionTime = 1,
				Cost = 5400
			},

			[8] = {
				Model = RPS.Assets.Models.Buildings.Housing4,
				Constructing = RPS.Assets.Models.Buildings.Housing4,
				Population = 12,
				Clothes = 'Cityfolk',
				Tax = 12,
				Timer = 3,
				ConstructionTime = 1,
				Cost = 8750
			},

			[9] = {
				Model = RPS.Assets.Models.Buildings.Housing4,
				Constructing = RPS.Assets.Models.Buildings.Housing4,
				Population = 12,
				Clothes = 'Beaurocrat',
				Tax = 16,
				Timer = 3,
				ConstructionTime = 1,
				Cost = 11500
			},

			[10] = {
				Model = RPS.Assets.Models.Buildings.Housing4,
				Constructing = RPS.Assets.Models.Buildings.Housing4,
				Population = 12,
				Clothes = 'Aristocrat',
				Tax = 20,
				Timer = 3,
				ConstructionTime = 1,
				Cost = 20000
			},
		},
		
		Barracks = {
			[0] = {
				Model = RPS.Assets.Models.Buildings.BarracksBeforeConstruction,
				Guards = 3,
			},

			[1] = {
				Model = RPS.Assets.Models.Buildings.Barracks,
				Constructing = RPS.Assets.Models.Buildings.BarracksBeforeConstruction,
				Guards = 7,
				ConstructionTime = 1,
				Cost = 500
			},
			
			[2] = {
				Model = RPS.Assets.Models.Buildings.Barracks,
				Constructing = RPS.Assets.Models.Buildings.Barracks,
				Guards = 12,
				ConstructionTime = 1,
				Cost = 2100
			},

			[3] = {
				Model = RPS.Assets.Models.Buildings.Barracks,
				Constructing = RPS.Assets.Models.Buildings.Barracks,
				Guards = 18,
				ConstructionTime = 1,
				Cost = 5550
			},

			[4] = {
				Model = RPS.Assets.Models.Buildings.Barracks,
				Constructing = RPS.Assets.Models.Buildings.Barracks,
				Guards = 25,
				ConstructionTime = 1,
				Cost = 12300
			},

			[5] = {
				Model = RPS.Assets.Models.Buildings.Barracks,
				Constructing = RPS.Assets.Models.Buildings.Barracks,
				Guards = 33,
				ConstructionTime = 1,
				Cost = 25000
			}
		},
		
		Market = {
			[0] = {
				Model = RPS.Assets.Models.Buildings.MarketBeforeConstruction
			},
			
			[1] = {
				Model = RPS.Assets.Models.Buildings.Market,
				Constructing = RPS.Assets.Models.Buildings.Market,
				Population = 8
			}
		},
		
		Wall = {
			[0] = {
				Model = RPS.Assets.Models.Buildings.Wall
			},
		},
		
		Guildhouse = {
			[0] = {
				Model = RPS.Assets.Models.Buildings.GuildhouseBeforeConstruction
			},
			
			[1] = {
				Model = RPS.Assets.Models.Buildings.Guildhouse,
				Constructing = RPS.Assets.Models.Buildings.Guildhouse
			}
		}
	},
	
}

return BuildingConfigs
