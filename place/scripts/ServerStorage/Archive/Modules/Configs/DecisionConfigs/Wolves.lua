--!strict
local RPS = game:GetService('ReplicatedStorage')
local SDS = game:GetService('SoundService')

local CFG_TYPES = require(RPS.Modules.Types.ConfigTypes)
local IMG_CONFIGS = require(RPS.Modules.Configs.ImageConfigs)

local Wolves: CFG_TYPES.DecisionConfig = {
	Name = 'Wolves',
	Recurring = false,
	Weight = 0,
	Queue = {
		Min = 1,
		Max = 3
	},
	
	Rarity = 'Common',
	DecisionPlaintiff = 1,

	Plaintiffs = {
		{ -- plaintiff 1
			Category = 'Farmer',
			WithoutHair = true,
			Rarity = 'Common',
			Animation = {'Character','Sad'},
			Gender = 'Male',
			
			Dialogue = {
				{
					Order = 1,
					Subject = RPS.Assets.Models.Animals.Wolf,
					CFrame = CFrame.new(0, 0, .5) * CFrame.Angles(0, math.rad(15), 0),
					Animation = {'Wolf', 'Idle'}
				},
				{
					Order = 2,
					Subject = RPS.Assets.Models.Animals.Chicken,
					CFrame = CFrame.new(0, -0.4, -1.6) * CFrame.Angles(0, math.rad(35), 0),
					Animation = {'Chicken', 'Idle'}
				},
				{
					Order = 3,
					Subject = 1,
					CFrame = CFrame.new(0, -4.5, -2),
					Animation = {'Character', 'Scared'}
				},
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
		Title = 'WOLVES!',
		Image = IMG_CONFIGS.Backgrounds.Court,
		
		Subjects = {
			{
				Subject = RPS.Assets.Models.Animals.Wolf,
				CFrame = CFrame.new(-0.5, -0.3, 1) * CFrame.Angles(0,math.rad(-55),0),
				Animation = {'Wolf', 'Idle'},
				Position = UDim2.fromScale(.65, .6),
				Size = UDim2.fromScale(.5, .6)
			},
			{
				Subject = RPS.Assets.Models.Animals.Chicken,
				CFrame = CFrame.new(0, -1.5, 0) * CFrame.Angles(0,math.rad(-70),0),
				Animation = {'Chicken', 'Idle'},
				Position = UDim2.fromScale(.3, .6),
				Size = UDim2.fromScale(.3, .6)
			}
		}
	},

	Choices = {
		['Send Guards'] = {
			Title = 'Send Guards',
			Order = 1,
			Reward = {
				When = 'Dialogue',
				Dispense = {
					Gold = 250,
					Reputation = 100,
					Transaction = Enum.AnalyticsEconomyTransactionType.Onboarding
				}
			},
			Subjects = {
				{
					Subject = RPS.Assets.Models.NPCs.Preloaded.Guard,
					CFrame = CFrame.new(0,-2.5,0) * CFrame.Angles(0,math.rad(70),0),
					Animation = {'Weapons', 'RightSpearHold'},
					Position = UDim2.fromScale(.25, .425),
					Size = UDim2.fromScale(.3,.6)
				},
				{
					Subject = RPS.Assets.Models.Animals.Wolf,
					CFrame = CFrame.new(0,0,1) * CFrame.Angles(0,math.rad(-70),0),
					Animation = {'Wolf', 'Idle'},
					Position = UDim2.fromScale(.65, .425),
					Size = UDim2.fromScale(.5,.6),
					ZIndex = 2
				}
			},
			
			Cutscene = {
				{
					Folder = 'Reaction',
					Info = TweenInfo.new(3, Enum.EasingStyle.Linear),
					FOV = {
						Start = 50
					},
					--Wipe = {1},
					--Music = SDS.Music.GuardsMarch,

					Spawn = {
						[1] = {
							Offset = 'Consistent',
							Amount = 1,
							Pivot = 'LeftSlanted',
							Subject = 1,
							Animation = {'Character', 'Wait'},
							Interval = 0,
						},
						[2] = {
							Offset = 'Consistent',
							Amount = 1,
							Pivot = 'Center',
							Subject = 'Guard',
							WithoutHair = true,
							Animation = {'Character', 'Agree'},
							Interval = 0,
						}
					}
				},
				{
					Folder = 'Exit',
					Info = TweenInfo.new(4, Enum.EasingStyle.Linear),
					--Wipe = {1},
					WipePreviousCutscene = true,
					Music = SDS.Music.GuardsMarch,
					FOV = {
						Start = 50,
						End = 45
					},
					
					Spawn = {
						[1] = {
							Offset = 'Consistent',
							Amount = 1,
							Subject = 1,
							Animation = {'Character', 'Run'},
							WalkSpeed = 16,
							Interval = .5,
						},
						[2] = {
							Offset = 'Consistent',
							Amount = 3,
							Subject = 'Guard',
							WithoutHair = true,
							Animation = {'Character', 'Run'},
							WalkSpeed = 16,
							Interval = .5,
						}
					}
				}
			},
			
			Outcome = {
				[1] = {
					Building = 'Farm',
					Spawn = {
						[1] = {
							Animation = {'Character', 'Celebrate'},
							Subject = 1,
							Pivot = 'Door',
							Prompt = {
								ActionText = 'Talk',
								Dialogue = {
									[1] = {
										Order = 1,
										Subject = RPS.Assets.Models.Animals.Wolf,
										CFrame = CFrame.new(0, 0, .5) * CFrame.Angles(0, math.rad(15), 0),
										Animation = {'Wolf', 'Idle'}
									},
									[2] = {
										Order = 2,
										Subject = RPS.Assets.Models.NPCs.Preloaded.Guard,
										CFrame = CFrame.new(0, -2, 0),
										Animation = {'Character', 'Flex'}
									},
								},
								Gift = true
							}
						},
						[2] = {
							Animation = {'Character', 'Idle'},
							Subject = 'Guard',
							Pivot = 'EntranceRightSide',
							WithoutHair = true
						},
						[3] = {
							Animation = {'Character', 'Wait'},
							Subject = 'Guard',
							Pivot = 'ViewCrops',
							WithoutHair = true
						}
					},
					Music = {
						Sound = SDS.Music.GuardsMarch,
						Volume = 2,
						Radius = 50
					}
				}
			}
		},
	},
}

return Wolves
