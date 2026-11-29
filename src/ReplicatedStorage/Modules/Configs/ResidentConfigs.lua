--!strict
local ResidentConfigs = {}

ResidentConfigs.Roles = {
	{'ROOMMATE'},
	{'MOM', 'DAD'},
	{'MOM', 'DAD', 'KID'},
	{'MOM', 'DAD', 'KID', 'GRANDMA'}
}

ResidentConfigs.Small = {
	KID = true
}

ResidentConfigs.Animations = {
	Walk = 'rbxassetid://507777826',
	Idle = 'rbxassetid://507766388',
	Sit = 'rbxassetid://2506281703'
}

ResidentConfigs.Activities = {
	Bed = {Text = '\u{1F634} ZZZ...', Pose = 'Lie', Height = 2.6},
	BunkBed = {Text = '\u{1F634} ZZZ...', Pose = 'Lie', Height = 2.7},
	Futon = {Text = '\u{1F634} ZZZ...', Pose = 'Lie', Height = 1.3},
	Hammock = {Text = '\u{1F634} SWINGY NAP', Pose = 'Lie', Height = 3.2},

	Sofa = {Text = '\u{1F6CB}\u{FE0F} CHILLING', Pose = 'Sit', Height = 2.4},
	Armchair = {Text = '\u{1F6CB}\u{FE0F} CHILLING', Pose = 'Sit', Height = 2.4},
	Divan = {Text = '\u{1F6CB}\u{FE0F} CHILLING', Pose = 'Sit', Height = 2.2},
	Majlis = {Text = '\u{2615} GUESTS ARE HERE!', Pose = 'Sit', Height = 2},
	Recliner = {Text = '\u{1F4FA} COMFY TIME', Pose = 'Sit', Height = 2.4},
	EggChair = {Text = '\u{1F4D6} HYGGE TIME', Pose = 'Sit', Height = 2.4},
	Pouf = {Text = '\u{1F60C} RESTING', Pose = 'Sit', Height = 2.1},
	Chair = {Text = '\u{1F37D}\u{FE0F} WAITING FOR FOOD', Pose = 'Sit', Height = 2.8},
	Kotatsu = {Text = '\u{1F375} WARM TOES', Pose = 'Sit', Height = 1.2},
	BeanBag = {Text = '\u{1F60C} FLOPPED', Pose = 'Sit', Height = 1.6},
	DeskChair = {Text = '\u{1F4BB} TYPING', Pose = 'Sit', Height = 2.4},
	BarStool = {Text = '\u{1F95B} SIPPING MILK', Pose = 'Sit', Height = 3.3},
	Bench = {Text = '\u{1F426} WATCHING BIRDS', Pose = 'Sit', Height = 2.1},
	Swing = {Text = '\u{1F606} WHEEE!', Pose = 'Sit', Height = 2.4},

	TV = {Text = '\u{1F4FA} WATCHING CARTOONS'},
	GamingPC = {Text = '\u{1F3AE} GAMING!'},
	Bookshelf = {Text = '\u{1F4DA} READING'},
	Stove = {Text = '\u{1F373} COOKING'},
	Fridge = {Text = '\u{1F95B} SNACK TIME'},
	Counter = {Text = '\u{1F52A} CHOPPING VEGGIES'},
	DiningTable = {Text = '\u{1F37D}\u{FE0F} EATING'},
	CoffeeTable = {Text = '\u{2615} COFFEE BREAK'},
	TeaTable = {Text = '\u{1F375} TEA TIME'},
	TeaSet = {Text = '\u{1F375} CAY TIME'},
	Dallah = {Text = '\u{2615} ARABIC COFFEE'},
	Tagine = {Text = '\u{1F372} MAKING TAGINE'},
	Grill = {Text = '\u{1F354} GRILLING'},
	Toilet = {Text = '\u{1F6BD} BUSY!'},
	Bathtub = {Text = '\u{1F6C1} BUBBLE BATH'},
	Sink = {Text = '\u{1F9FC} WASHING HANDS'},
	Plant = {Text = '\u{1F4A7} WATERING'},
	Bonsai = {Text = '\u{2702}\u{FE0F} TRIMMING BONSAI'},
	Cactus = {Text = '\u{1F4A7} WATERING'},
	Talavera = {Text = '\u{1F338} FRESH FLOWERS'},
	Aquarium = {Text = '\u{1F41F} FEEDING FISH'},
	Trampoline = {Text = '\u{1F938} BOING!', Pose = 'Bounce', Height = 4.5},
	Duck = {Text = '\u{1F986} QUACK!'},
	Fireplace = {Text = '\u{1F525} COZY FIRE'},
	Mabkhara = {Text = '\u{2728} BUKHOOR'},
	Candles = {Text = '\u{1F56F}\u{FE0F} LIGHTING CANDLES'},
	Wardrobe = {Text = '\u{1F455} PICKING CLOTHES'},
	Dresser = {Text = '\u{1F455} PICKING CLOTHES'},
	Nightstand = {Text = '\u{23F0} SETTING ALARM'},
	FoldingScreen = {Text = '\u{1F458} CHANGING'},
	Rug = {Text = '\u{1F9D8} STRETCHING'},
	FurRug = {Text = '\u{1F9D8} STRETCHING'},
	FloorLamp = {Text = '\u{1F4A1} LIGHTS ON'},
	PaperLantern = {Text = '\u{1F4A1} LIGHTS ON'},
	RedLantern = {Text = '\u{1F4A1} LIGHTS ON'},
	BrassLantern = {Text = '\u{1F4A1} LIGHTS ON'},
	MosaicLamp = {Text = '\u{1F4A1} LIGHTS ON'},
	Fanoos = {Text = '\u{1F4A1} LIGHTS ON'},
	Fan = {Text = '\u{1F32C}\u{FE0F} COOLING DOWN'},
	GrandfatherClock = {Text = '\u{23F0} WHAT TIME IS IT?'},
	SideTable = {Text = '\u{2615} COFFEE BREAK'},
	Crib = {Text = '\u{1F476} BABY NAP TIME'},
	Desk = {Text = '\u{270F}\u{FE0F} DOING HOMEWORK'},
	ToyBox = {Text = '\u{1F9F8} TOY TIME'},
	TeddyBear = {Text = '\u{1F917} BIG HUGS'},
	Mirror = {Text = '\u{1F60E} LOOKING GOOD'},
	Dishwasher = {Text = '\u{1F37D}\u{FE0F} LOADING DISHES'},
	KitchenIsland = {Text = '\u{1F95E} MAKING PANCAKES'},
	Microwave = {Text = '\u{1F37F} POPCORN!'},
	WashingMachine = {Text = '\u{1F455} LAUNDRY DAY'},
	Shower = {Text = '\u{1F6BF} SPLISH SPLASH'},
	TowelRack = {Text = '\u{1F4A6} DRYING OFF'},
	ArcadeMachine = {Text = '\u{1F579}\u{FE0F} HIGH SCORE!'},
	PoolTable = {Text = '\u{1F3B1} POOL TIME'},
	BallPit = {Text = '\u{1F388} BALL PIT PARTY', Pose = 'Bounce', Height = 2.5},
	Slide = {Text = '\u{1F606} WHEEE!'},
	Telescope = {Text = '\u{1F320} STAR GAZING'},
	Mailbox = {Text = '\u{1F4EC} CHECKING MAIL'},
	FlowerBed = {Text = '\u{1F33B} GARDENING'},
	GardenGnome = {Text = '\u{1F44B} SAYING HI'},
	Doghouse = {Text = '\u{1F436} PLAYING WITH DOG'},
	Tree = {Text = '\u{1F34E} PICKING APPLES'},
	SwimmingPool = {Text = '\u{1F3CA} SPLASH!', Pose = 'Bounce', Height = 1.5}
}

ResidentConfigs.Stroll = '\u{1F6B6} STROLLING'
ResidentConfigs.Duration = {6, 12}

return ResidentConfigs
