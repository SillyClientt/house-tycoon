--!strict
local RPS = game:GetService('ReplicatedStorage')

local data = {
	Gold = 1000000,
	TreasuryGold = 0,
	Prestige = 0,
	Reputation = 0,
	
	Onboarding = 'Coronation',
	
	Invasion = {
		Threat = 1,
		Consecutives = 0,
		Completed = 0,
		LastInvasion = '',
		Timer = 120,
		
		StoredInvasion = {
			Active = false,
			Saved = nil
		}
	},
	
	Decisions = {
		Queued = {},
		Completed = {},
		
		Current = {
			Name = 'Wolves',
			Phase = 1,
			
			
			Choice = nil,
			RewardDispensed = false,
			DeductionDispensed = false,
		},
	},
	
	PersistentNPCs = {
		Knights = {},
		Guards = {}
	},
	
	Buildings = {
		['Treasury'] = {
			Upgrading = false,
			TimeRemaining = 0,
			Level = 1
		},
		
		['Farm1'] = {
			Upgrading = false,
			TimeRemaining = 0,
			Level = 1,
			Farmers = 'Farmer1',
		},
		['Farm2'] = {
			Upgrading = false,
			TimeRemaining = 0,
			Level = 0,
			Farmers = 'Farmer1',
		},
		['Granary'] = {
			Upgrading = false,
			TimeRemaining = 0,
			Level = 0
		},
		
		['Barracks'] = {
			Upgrading = false,
			TimeRemaining = 0,
			Level = 0
		},
		['Market'] = {
			Upgrading = false,
			TimeRemaining = 0,
			Level = 0
		},
		['Guildhouse'] = {
			Upgrading = false,
			TimeRemaining = 0,
			Level = 0
		},
		
		['Housing1'] = {
			Upgrading = false,
			TimeRemaining = 0,
			Level = 0
		},
		['Housing2'] = {
			Upgrading = false,
			TimeRemaining = 0,
			Level = 0
		},
		['Housing3'] = {
			Upgrading = false,
			TimeRemaining = 0,
			Level = 1
		},
		
		['Walls'] = {
			Upgrading = false,
			TimeRemaining = 0,
			Level = 0
		},
	},
	
	LastLogin = 0,
	Playtime = 0
}

return data