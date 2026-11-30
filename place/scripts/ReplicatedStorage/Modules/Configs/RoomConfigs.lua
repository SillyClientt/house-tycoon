--!strict
local RoomConfigs = {}

local RPS = game:GetService('ReplicatedStorage')

local FRN_CONFIGS = require(RPS.Modules.Configs.FurnitureConfigs)

RoomConfigs.Kinds = {
	{Id = 'Bedroom', Name = 'Bedroom', Items = {'Bed', 'BunkBed', 'Futon', 'Hammock', 'CarBed', 'CanopyBed', 'Crib', 'KingBed', 'SingleBed', 'WaterBed', 'LoftBed', 'RocketBed'}},
	{Id = 'Bathroom', Name = 'Bathroom', Items = {'Toilet', 'Bathtub', 'Shower', 'ClawTub', 'CornerShower'}},
	{Id = 'Kitchen', Name = 'Kitchen', Items = {'Stove', 'Fridge', 'PizzaOven', 'KitchenIsland', 'Oven', 'DoubleFridge', 'KitchenSink'}},
	{Id = 'Dining', Name = 'Dining Room', Items = {'DiningTable', 'RoundTable', 'LongTable', 'TeaTable'}},
	{Id = 'Living', Name = 'Living Room', Items = {'Sofa', 'TV', 'Armchair', 'Divan', 'Majlis', 'Recliner', 'Kotatsu', 'Fireplace', 'CornerSofa', 'LoveSeat', 'Sectional', 'TVStand'}},
	{Id = 'Office', Name = 'Office', Items = {'OfficeDesk', 'ComputerDesk', 'FilingCabinet', 'Printer', 'DrawingTable', 'Desk'}},
	{Id = 'Playroom', Name = 'Playroom', Items = {'ToyBox', 'BallPit', 'Slide', 'Trampoline', 'RockingHorse', 'ToyTrain', 'Dollhouse', 'PlayKitchen', 'ArtTable', 'PuppetTheater', 'Racetrack'}},
	{Id = 'Laundry', Name = 'Laundry Room', Items = {'WashingMachine', 'Dryer', 'IroningBoard', 'LaundryBasket'}},
	{Id = 'Gym', Name = 'Home Gym', Items = {'Treadmill', 'ExerciseBike', 'WeightBench', 'DumbbellRack', 'PunchingBag', 'YogaMat'}},
	{Id = 'GameRoom', Name = 'Game Room', Items = {'ArcadeMachine', 'PoolTable', 'GamingPC', 'Foosball', 'AirHockey'}},
	{Id = 'Garage', Name = 'Garage', Items = {'Car', 'Workbench', 'ToolRack', 'Bicycle'}}
}

RoomConfigs.Pets = {'CatTree', 'HamsterCage', 'BunnyHutch', 'Doghouse', 'Aquarium', 'Fishbowl', 'BirdCage'}

RoomConfigs.Bright = 0.6
RoomConfigs.Dim = 0.35
RoomConfigs.Ambient = 0.12
RoomConfigs.WindowRange = 4
RoomConfigs.WindowStrength = 0.8
RoomConfigs.DoorRange = 2.5
RoomConfigs.DoorStrength = 0.45

for id, item in FRN_CONFIGS.Items do
	if item.Room then
		for _, kind in RoomConfigs.Kinds do
			if kind.Id == item.Room and not table.find(kind.Items, id) then
				table.insert(kind.Items, id)
			end
		end
	end
end

return RoomConfigs
