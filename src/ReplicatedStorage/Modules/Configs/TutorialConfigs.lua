--!strict
local TutorialConfigs = {}

TutorialConfigs.Done = 99
TutorialConfigs.SkipFrom = 3
TutorialConfigs.Reward = 1000
TutorialConfigs.Search = 'BED'
TutorialConfigs.Windows = {'Daily', 'Store', 'Career', 'Streets', 'Settings'}

TutorialConfigs.Steps = {
	{Id = 'Claim', Icon = 'House', Title = 'GET YOUR OWN STREET!', Text = 'FOLLOW THE ARROW AND STAND ON THE GLOWING PAD.', Arrow = 'ClaimPad'},
	{Id = 'Client', Icon = 'Clipboard', Title = 'PICK A CLIENT!', Text = 'GO TO YOUR JOB BOARD, PRESS READ, THEN TAP LET\'S GO ON FREE BUILD.', Arrow = 'Board'},
	{Id = 'Walls', Icon = 'Wall', Title = 'BUILD A ROOM!', Text = 'TAP BUILD. HOLD AND DRAG ON THE GRASS TO MAKE 4 WALLS THAT CLOSE A ROOM.', Focus = 'Wall'},
	{Id = 'Floor', Icon = 'Floor', Title = 'ADD A FLOOR!', Text = 'TAP FLOORS, THEN TAP INSIDE YOUR ROOM.', Focus = 'Floor'},
	{Id = 'Door', Icon = 'Door', Title = 'ADD A DOOR!', Text = 'TAP DOOR, THEN TAP ONE OF YOUR WALLS.', Focus = 'Door'},
	{Id = 'Window', Icon = 'Window', Title = 'ADD A WINDOW!', Text = 'TAP WINDOW, THEN TAP ANOTHER WALL.', Focus = 'Window'},
	{Id = 'Roof', Icon = 'Roof', Title = 'PUT A ROOF ON!', Text = 'TAP ROOF, THEN TAP INSIDE YOUR ROOM.', Focus = 'Roof'},
	{Id = 'Furnish', Icon = 'Sofa', Title = 'MAKE IT COSY!', Text = 'TAP SHOP, PICK A BED AND PLACE IT IN YOUR HOUSE.', Focus = 'Furnish'},
	{Id = 'Sell', Icon = 'Cash', Title = 'SELL YOUR HOUSE!', Text = 'YOUR HOUSE IS DONE! GO TO YOUR JOB BOARD AND PRESS SELL.', Arrow = 'Board'}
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
	{Button = 'Jobs', Icon = 'Clipboard', Title = 'JOBS', Text = 'SEE EVERY CLIENT WAITING FOR A HOUSE.'},
	{Button = 'Career', Icon = 'Briefcase', Title = 'CAREER', Text = 'LEVEL UP YOUR BUILDER JOBS FOR RICHER CLIENTS.'},
	{Button = 'Store', Icon = 'Star', Title = 'STORE', Text = 'PASSES AND BOOSTS LIVE HERE.'},
	{Button = 'Daily', Icon = 'Calendar', Title = 'DAILY', Text = 'COME BACK EVERY DAY FOR REWARDS AND QUESTS.'},
	{Button = 'Streets', Icon = 'House', Title = 'STREETS', Text = 'VISIT OTHER BUILDERS AND LIKE THEIR HOUSES.'},
	{Button = 'Gift', Icon = 'Gift', Title = 'FREE GIFTS', Text = 'PLAY TO OPEN A FREE GIFT EVERY FEW MINUTES.'},
	{Button = 'Settings', Icon = 'Gear', Title = 'SETTINGS', Text = 'CHANGE SOUNDS, GRID AND MORE.'}
}

return TutorialConfigs
