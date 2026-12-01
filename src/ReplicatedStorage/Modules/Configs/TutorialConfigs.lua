--!strict
local TutorialConfigs = {}

TutorialConfigs.Done = 99
TutorialConfigs.SkipFrom = 3
TutorialConfigs.Reward = 1000
-- small cash after each tutorial step (paid once, when the step is done)
TutorialConfigs.StepRewards = {
	Walls = 100,
	Floor = 50,
	Door = 50,
	Window = 50,
	Roof = 75,
	Furnish = 75
}
TutorialConfigs.Search = 'COZY BED'
TutorialConfigs.Windows = {'Daily', 'Store', 'Career', 'Streets', 'Settings'}
TutorialConfigs.NearBoard = 14
-- after this many finished houses the player gets no more "go here, do this" hints or arrows
TutorialConfigs.GuideHouses = 2

TutorialConfigs.Steps = {
	{Id = 'Claim', Icon = 'House'},
	{Id = 'Client', Icon = 'Clipboard'},
	{Id = 'Walls', Icon = 'Wall', Tool = 'Wall'},
	{Id = 'Floor', Icon = 'Floor', Tool = 'Floor'},
	{Id = 'Door', Icon = 'Door', Tool = 'Door'},
	{Id = 'Window', Icon = 'Window', Tool = 'Window'},
	{Id = 'Roof', Icon = 'Roof', Tool = 'Roof'},
	{Id = 'Furnish', Icon = 'Sofa'},
	{Id = 'Sell', Icon = 'Cash'}
}

TutorialConfigs.Hints = {
	Pad = {Icon = 'House', Text = 'GO HERE!'},
	Board = {Icon = 'Clipboard', Text = 'GO TO YOUR BOARD!'},
	Read = {Icon = 'Hand', Text = 'PRESS READ!'},
	Go = {Icon = 'Hand', Text = 'TAP LET\'S GO!'},
	Back = {Icon = 'Hand', Text = 'TAP BACK!'},
	Build = {Icon = 'Hammer', Text = 'TAP BUILD!'},
	Wall = {Icon = 'Wall', Text = 'TAP WALLS!'},
	Floor = {Icon = 'Floor', Text = 'TAP FLOORS!'},
	Door = {Icon = 'Door', Text = 'TAP DOOR!'},
	Window = {Icon = 'Window', Text = 'TAP WINDOW!'},
	Roof = {Icon = 'Roof', Text = 'TAP ROOF!'},
	Drag = {Icon = 'Wall', Text = 'DRAG LIKE THIS!'},
	Room = {Icon = 'Wall', Text = 'DRAG CORNER TO CORNER!'},
	Inside = {Icon = 'Hand', Text = 'TAP HERE!'},
	OnWall = {Icon = 'Hand', Text = 'TAP THIS WALL!'},
	Stop = {Icon = 'Hand', Text = 'TAP STOP!'},
	Shop = {Icon = 'Sofa', Text = 'TAP SHOP!'},
	Bed = {Icon = 'Sofa', Text = 'TAP THE BED!'},
	Place = {Icon = 'Hand', Text = 'TAP HERE!'},
	Sell = {Icon = 'Cash', Text = 'TAP SELL!'}
}

TutorialConfigs.Tools = {
	Walls = {'Wall', 'Bulldoze'},
	Floor = {'Floor'},
	Door = {'Door'},
	Window = {'Window'},
	Roof = {'Roof'}
}

TutorialConfigs.Menu = {
	Home = 'Client',
	Build = 'Walls',
	Furnish = 'Furnish'
}

TutorialConfigs.Tour = {
	{Button = 'Jobs', Icon = 'Clipboard', Title = 'JOBS'},
	{Button = 'Career', Icon = 'Briefcase', Title = 'CAREER'},
	{Button = 'Store', Icon = 'Star', Title = 'STORE'},
	{Button = 'Daily', Icon = 'Calendar', Title = 'DAILY'},
	{Button = 'Streets', Icon = 'House', Title = 'STREETS'},
	{Button = 'Gift', Icon = 'Gift', Title = 'FREE GIFTS'},
	{Button = 'Settings', Icon = 'Gear', Title = 'SETTINGS'}
}

return TutorialConfigs
