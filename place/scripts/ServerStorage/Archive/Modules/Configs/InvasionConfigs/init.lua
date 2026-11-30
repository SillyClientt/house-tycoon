--!strict
local RPS = game:GetService('ReplicatedStorage')

local CFG_TYPES = require(RPS.Modules.Types.ConfigTypes)

local InvasionConfigs: {Units: {[string]: {[number]: CFG_TYPES.UnitConfig}}, Invasions: {[string]: CFG_TYPES.InvasionConfig}} = {
	Units = {
		-- knights
		['Bjorn'] = {
			[1] = {
				Model = RPS.Assets.Models.NPCs.Knights.Bjorn,
				Health = 120,
				Damage = 50,
				Rate = 3,
				Range = 10,
				Cost = 300,
				MinThreatTier = 1,
				Weight = 30,
				DamageDelay = 0.4,
				WalkSpeed = 24,
				Name = {
					Title = 'Bjorn',
					Color = Color3.new(0.811154, 1, 0.944076)
				}
			}
		},
		['Thorn'] = {
			[1] = {
				Model = RPS.Assets.Models.NPCs.Knights.Thorn,
				Health = 360,
				Damage = 45,
				Rate = 2.5,
				Range = 10,
				Cost = 300,
				MinThreatTier = 1,
				Weight = 30,
				DamageDelay = 0.4,
				WalkSpeed = 24,
				Name = {
					Title = 'Thorn',
					Color = Color3.new(0.573571, 0.820371, 1)
				}
			}
		},
		['Arthur'] = {
			[1] = {
				Model = RPS.Assets.Models.NPCs.Knights.Arthur,
				Health = 600,
				Damage = 30,
				Rate = 2,
				Range = 14,
				Cost = 300,
				MinThreatTier = 1,
				Weight = 30,
				DamageDelay = 0.4,
				WalkSpeed = 18,
				Name = {
					Title = 'Arthur',
					Color = Color3.new(1, 0.965072, 0.508705)
				}
			}
		},
		['Dracula'] = {
			[1] = {
				Model = RPS.Assets.Models.NPCs.Knights.Dracula,
				Health = 430,
				Damage = 40,
				Rate = 3,
				Range = 17,
				Cost = 300,
				MinThreatTier = 1,
				Weight = 30,
				DamageDelay = 0.4,
				WalkSpeed = 16,
				Name = {
					Title = 'Dracula',
					Color = Color3.new(1, 0.40827, 0.439338)
				}
			}
		},
		['Seraphine'] = {
			[1] = {
				Model = RPS.Assets.Models.NPCs.Knights.Seraphine,
				Health = 1000,
				Damage = 15,
				Rate = 2.3,
				Range = 12,
				Cost = 300,
				MinThreatTier = 1,
				Weight = 30,
				DamageDelay = 0.4,
				WalkSpeed = 18,
				Name = {
					Title = 'Seraphine',
					Color = Color3.new(0.857649, 1, 0.488792)
				}
			}
		},
		['Stormbow'] = {
			[1] = {
				Model = RPS.Assets.Models.NPCs.Knights.Stormbow,
				Health = 200,
				Damage = 45,
				Rate = 3,
				Range = 60,
				Cost = 300,
				MinThreatTier = 1,
				Weight = 30,
				DamageDelay = 0.4,
				WalkSpeed = 26,
				Name = {
					Title = 'Stormbow',
					Color = Color3.new(0.882963, 0.593194, 1)
				}
			}
		},
		['Tensen'] = {
			[1] = {
				Model = RPS.Assets.Models.NPCs.Knights.Tensen,
				Health = 450,
				Damage = 35,
				Rate = 2.7,
				Range = 12,
				Cost = 300,
				MinThreatTier = 1,
				Weight = 30,
				DamageDelay = 0.4,
				WalkSpeed = 21,
				Name = {
					Title = 'Tensen',
					Color = Color3.new(1, 0.921798, 0.51577)
				}
			}
		},
		
		-- troops
		['Guard'] = {
			[1] = {
				Model = 'Guard',
				Health = 150,
				Damage = 20,
				Rate = 2.5,
				Range = 12,
				Cost = 150,
				MinThreatTier = 1,
				Weight = 75,
				DamageDelay = 0.4,
				WalkSpeed = 20
			}
		},
		
		-- enemies
		['Bandit'] = {
			[1] = {
				Model = 'Bandit',
				Health = 75,
				Damage = 12,
				Rate = 2.8,
				Range = 8,
				Cost = 100,
				MinThreatTier = 1,
				Weight = 100,
				DamageDelay = 0.4,
				WalkSpeed = 16,
				Reward = {
					Gold = 10
				}
			}
		},
		['Brute'] = {
			[1] = {
				Model = 'Brute',
				Scale = 1.5,
				Health = 300,
				Damage = 25,
				Rate = 4,
				Range = 8,
				Cost = 250,
				MinThreatTier = 1,
				Weight = 100,
				DamageDelay = 0.4,
				WalkSpeed = 12,
				Reward = {
					Gold = 30
				}
			}
		},
		['Reaver'] = {
			[1] = {
				Model = 'Reaver',
				Health = 100,
				Damage = 18,
				Rate = 2.3,
				Range = 8,
				Cost = 150,
				MinThreatTier = 1,
				Weight = 100,
				DamageDelay = 0.4,
				WalkSpeed = 18,
				Reward = {
					Gold = 30
				}
			}
		},
	},
	
	Invasions = {}
}

for _, child in script:GetChildren() do
	if child:IsA('ModuleScript') then
		InvasionConfigs.Invasions[child.Name] = require(child) :: CFG_TYPES.InvasionConfig
	end
end

return InvasionConfigs
