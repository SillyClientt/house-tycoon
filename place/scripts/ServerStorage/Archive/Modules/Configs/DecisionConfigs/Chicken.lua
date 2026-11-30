--!strict
local RPS = game:GetService('ReplicatedStorage')
local SDS = game:GetService('SoundService')

local CFG_TYPES = require(RPS.Modules.Types.ConfigTypes)
local IMG_CONFIGS = require(RPS.Modules.Configs.ImageConfigs)

local Chicken: CFG_TYPES.DecisionConfig = {
	Recurring = false,
	Weight = 0,
	Queue = {
		Min = 1,
		Max = 3
	},
	
	Rarity = 'Common',
	DecisionPlaintiff = 2,

	Plaintiffs = {
		{ -- plaintiff 1
			Category = 'Noble',
			Rarity = 'Common',
			Animation = {'Character','Hopeful'},
			Gender = 'Female',
			
			Dialogue = {
				{
					Order = 1,
					Subject = RPS.Assets.Models.Animals.Chicken,
					CFrame = CFrame.new(0, -0.4, -1.6) * CFrame.Angles(0, math.rad(35), 0),
					Animation = {'Chicken', 'Idle'}
				},
				{
					Order = 2,
					Subject = RPS.Assets.Models.Props.Crown,
					CFrame = CFrame.new(0, 0, -2)
				},
				{
					Order = 3,
					Subject = 1,
					CFrame = CFrame.new(0, -4.5, -2),
					Animation = {'Character', 'Scared'}
				},
			}
		},
		{ -- plaintiff 2
			Category = RPS.Assets.Models.Animals.Chicken,
			Animation = {'Chicken','Idle'},
			Mumble = SDS.Mumbles.Animals.Chicken,

			Dialogue = {
				{
					Order = 4,
					Subject = RPS.Assets.Models.Props.Hay,
					CFrame = CFrame.new(0, 0, -2),
				}
			}
		}
	},

	Requires = {
		NPCs = {
			Knight = {
				Common = 0,
				Uncommon = 0,
				Rare = 0,
				Epic = 0,
				Legendary = 0
			},
		},

		Buildings = {
			Farm = 0,
		},

		Choices = {
			Chicken = 'Pardon'
		},


	},

	Portrait = {
		Title = 'CHICKEN IN THE PALACE!',
		Image = IMG_CONFIGS.Backgrounds.Court,
		
		Subjects = {
			Victim = {
				Subject = 1,
				CFrame = CFrame.new(0, -2.5, 0) * CFrame.Angles(0,math.rad(60),0),
				Animation = {'Character', 'Angry'},
				Position = UDim2.fromScale(.3, .6),
				Size = UDim2.fromScale(.3, .6)
			},
			Aggressor = {
				Subject = 2,
				CFrame = CFrame.new(0, -1.5, 0) * CFrame.Angles(0,math.rad(-60),0),
				Animation = {'Chicken', 'Idle'},
				Position = UDim2.fromScale(.7, .6),
				Size = UDim2.fromScale(.3, .6)
			},
			Witness = {
				CFrame = CFrame.new(0, -2.6, 3),
				Animation = {'Character', 'Sit'},
				Position = UDim2.fromScale(.5, .5),
				Size = UDim2.fromScale(.3, .6)
			}
		}
	},

	Choices = {
		Release = {
			Gold = 0,
			Reputation = 10,
			Subjects = {
				Subject1 = {
					Subject = 2,
					CFrame = CFrame.new(0, -2.5, 0) * CFrame.Angles(0,math.rad(60),0),
					Animation = {'Character', 'Angry'},
					Position = UDim2.fromScale(.3, .6),
					Size = UDim2.fromScale(.3, .6)
				}
			}
		},

		Cook = {
			Gold = 0,
			Reputation = -10,
			Subjects = {
				Subject1 = {
					Subject = 2,
				}
			}
		},

		Knight = {
			Gold = -10,
			Reputation = 0,
			Subjects = {
				Subject1 = {
					Subject = 2,
				}
			}
		}
	},
}

return Chicken
