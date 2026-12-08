--!strict
local HouseServiceServer = {}

--// Services
local PLS = game:GetService('Players')
local HTS = game:GetService('HttpService')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local WKS = game:GetService('Workspace')

--// Modules
local DAT_Server = require(RPS.Modules.Packages.DataService).server
local ECN_SSignals = require(SSG.Modules.Services.EconomyService.EconomyServerSignals)
local ANL_SSignals = require(SSG.Modules.Services.AnalyticsService.AnalyticsServerSignals)
local PLT_SSignals = require(SSG.Modules.Services.PlotService.PlotServerSignals)
local HSE_SSignals = require(script.Parent.HouseServerSignals)
local PLT_Server = require(SSG.Modules.Services.PlotService.PlotServiceServer)
local JOB_CONFIGS = require(RPS.Modules.Configs.JobConfigs)
local STL_CONFIGS = require(RPS.Modules.Configs.StyleConfigs)
local JOB_UTILS = require(RPS.Modules.Utils.JobUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local PRO_UTILS = require(RPS.Modules.Utils.ProfessionUtils)
local BNS_UTILS = require(RPS.Modules.Utils.BonusUtils)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local FRN_UTILS = require(RPS.Modules.Utils.FurnitureUtils)
local EVT_CONFIGS = require(RPS.Modules.Configs.EventConfigs)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local STR_CONFIGS = require(RPS.Modules.Configs.StoreConfigs)

local TRIM = {Side = true, Top = true, Bottom = true, Roof = true, FlagA = true}
local IDLE_COLORS = {Color3.fromRGB(255, 150, 60), Color3.fromRGB(255, 255, 255)}

local random = Random.new()
local pending: {[Instance]: boolean} = {}
local lastReject: {[Player]: number} = {}
local remotes = RPS.Remotes.HouseService
local housesDone: {[Player]: IntValue} = {}

local function notify(Player: Player, Message: string, Good: boolean)
	if Good then
		RPS.Remotes.InterfaceService.Notify:FireClient(Player, Message, Color3.fromRGB(90, 255, 120))
	else
		RPS.Remotes.InterfaceService.Notify:FireClient(Player, Message, Color3.fromRGB(255, 90, 90), 'Error')
	end
end

local function reward(Player: Player, Amount: number, Tag: string): number
	local multiplier = Player:GetAttribute('CashMultiplier')
	local paid = math.floor(Amount * (if typeof(multiplier) == 'number' then multiplier else 1))

	if paid > 0 then
		ECN_SSignals.Reward:Fire(Player, {Dirhams = paid, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.Gameplay}, Tag)
	end

	return paid
end

local function pick<T>(List: {T}): T
	return List[random:NextInteger(1, #List)]
end

local function getOwner(Plot: Instance): Player?
	local owner = Plot:GetAttribute('Owner')

	return if typeof(owner) == 'number' then PLS:GetPlayerByUserId(owner) else nil
end

local function ownsLot(Player: Player, Lot: Instance): boolean
	local plot = PLT_Server:GetPlot(Player)

	return plot ~= nil and Lot:IsDescendantOf(plot) and Lot:GetAttribute('Unlocked') == true
end

local function clearBuilds(Lot: Instance)
	for _, story in BLD_UTILS.GetStories(Lot) do
		for _, folder in (story:FindFirstChild('Builds') :: Folder):GetChildren() do
			folder:ClearAllChildren()
		end
	end
end

local function getLot(Player: Player, LotName: any): Instance?
	local plot = PLT_Server:GetPlot(Player)

	if not plot or typeof(LotName) ~= 'string' then
		return nil
	end

	local lot = (plot:FindFirstChild('Lots') :: Folder):FindFirstChild(LotName)

	if lot and ownsLot(Player, lot) then
		return lot
	end

	return nil
end

local function colorBoard(Lot: Instance, Colors: {Color3})
	for _, part in (Lot:FindFirstChild('Board') :: BasePart):GetChildren() do
		if part:IsA('BasePart') then
			if TRIM[part.Name] then
				part.Color = Colors[1]
			elseif part.Name == 'FlagB' then
				part.Color = Colors[2]
			end
		end
	end
end

local function hasBuilds(Lot: Instance): boolean
	for _, story in BLD_UTILS.GetStories(Lot) do
		for _, folder in (story:FindFirstChild('Builds') :: Folder):GetChildren() do
			if #folder:GetChildren() > 0 then
				return true
			end
		end
	end

	return false
end

local function countStories(Lot: Instance): number
	local count = 0

	for _, story in BLD_UTILS.GetStories(Lot) do
		if #BLD_UTILS.GetFolder(story, 'Floors'):GetChildren() > 0 then
			count += 1
		end
	end

	return count
end

local function complete(Player: Player, Lot: Instance)
	local _, _, _, _, _, stars, _, report = JOB_UTILS.Evaluate(Lot)

	HSE_SSignals.Completed:Fire(Player, {
		Type = Lot:GetAttribute('JobType'),
		Stars = stars,
		Rooms = if report then report.Rooms else {},
		Stories = countStories(Lot)
	})
end

local function tag(Item: Instance, Player: Player, Category: string, Id: string)
	Item:SetAttribute('Owner', Player.UserId)
	Item:SetAttribute('Category', Category)
	Item:SetAttribute('Id', Id)
	Item:SetAttribute('Cost', 0)
end

local function buildRenovation(Player: Player, Lot: Instance)
	local bounds = GRD_UTILS.GetBounds(Lot)
	local width = math.min(8, bounds.X1 - bounds.X0 - 2)
	local depth = math.min(7, bounds.Z1 - bounds.Z0 - 2)
	local x0 = bounds.X0 + math.floor((bounds.X1 - bounds.X0 - width) / 2)
	local z0 = bounds.Z0 + 2
	local x1, z1 = x0 + width, z0 + depth
	local split = x0 + math.floor(width / 2)
	local wallConfig = BLD_CONFIGS.Walls.OldWall
	local floorConfig = BLD_CONFIGS.Floors.OldFloor
	local walls = BLD_UTILS.GetFolder(Lot, 'Walls')
	local doors = {}

	for _, key in GRD_UTILS.GetRectCells(x0, z0, x1 - 1, z1 - 1, bounds) do
		if BLD_UTILS.CanPlaceCell(Lot, 'Floors', key) then
			local floor = BLD_UTILS.CreateCell(Lot, 'Floors', floorConfig, key)
			tag(floor, Player, 'Floors', 'OldFloor')
			floor.Parent = BLD_UTILS.GetFolder(Lot, 'Floors')
		end
	end

	local lines = {{x0, z0, x1, z0}, {x0, z1, x1, z1}, {x0, z0, x0, z1}, {x1, z0, x1, z1}, {split, z0, split, z1}, {x0, z0 + 3, split, z0 + 3}}

	for index, line in lines do
		local keys = GRD_UTILS.GetLineEdges(line[1], line[2], line[3], line[4], bounds)

		for keyIndex, key in keys do
			if BLD_UTILS.CanPlaceWall(Lot, key) then
				local wall = BLD_UTILS.CreateWall(Lot, wallConfig, key)
				tag(wall, Player, 'Walls', 'OldWall')
				wall.Parent = walls

				if keyIndex == math.ceil(#keys / 2) and (index == 1 or index >= 5) then
					table.insert(doors, wall)
				end
			end
		end
	end

	for _, wall in doors do
		local door = BLD_UTILS.CreateOpening(Lot, BLD_CONFIGS.Openings.Door, wallConfig, wall.Name)
		tag(door, Player, 'Openings', 'Door')
		door:SetAttribute('WallId', 'OldWall')
		wall:Destroy()
		door.Parent = walls
	end

	local placed = 0

	for _ = 1, 30 do
		if placed >= 4 then
			break
		end

		local half = PLT_CONFIGS.CellSize * PLT_CONFIGS.MaxCells / 2
		local x = (random:NextInteger(x0, x1 - 1) + 0.5) * PLT_CONFIGS.CellSize - half
		local z = (random:NextInteger(z0, z1 - 1) + 0.5) * PLT_CONFIGS.CellSize - half
		local sx, sz = FRN_UTILS.GetFootprint('JunkPile', 0)

		if FRN_UTILS.CanPlace(Lot, 'JunkPile', x, z, 0) then
			local junk = (FRN_UTILS.GetAsset('JunkPile') :: Model):Clone()
			junk:PivotTo(FRN_UTILS.GetCFrame(Lot, 'JunkPile', x, z, 0))
			tag(junk, Player, 'Furniture', 'JunkPile')
			junk:SetAttribute('LocalX', x)
			junk:SetAttribute('LocalZ', z)
			junk:SetAttribute('SizeX', sx)
			junk:SetAttribute('SizeZ', sz)
			junk.Parent = BLD_UTILS.GetFolder(Lot, 'Furniture')
			placed += 1
		end
	end
end

local function addHouse(Player: Player)
	local value = housesDone[Player]
	local plot = PLT_Server:GetPlot(Player)

	if value then
		value.Value += 1
	end

	if DAT_Server:hasProfile(Player) then
		DAT_Server:update(Player, 'Houses', function(Old)
			return (Old or 0) + 1
		end)
	end

	if plot then
		task.defer(function()
			for _, lot in (plot:FindFirstChild('Lots') :: Folder):GetChildren() do
				if not lot:GetAttribute('JobStyle') and lot:GetAttribute('State') ~= 'Rented' then
					HouseServiceServer:NewOffers(lot)
				end
			end
		end)
	end
end

function HouseServiceServer:Init()
	for _, plot in WKS.Plots:GetChildren() do
		for _, lot in plot:WaitForChild('Lots'):GetChildren() do
			HouseServiceServer:SetupLot(lot)
		end
	end

	PLT_SSignals.Released:Connect(function(Plot)
		for _, lot in (Plot:FindFirstChild('Lots') :: Folder):GetChildren() do
			if lot:GetAttribute('State') == 'Rented' then
				lot:SetAttribute('State', nil)
				HSE_SSignals.RentEnded:Fire(lot)
			end
		end

		task.defer(function()
			for _, lot in (Plot:FindFirstChild('Lots') :: Folder):GetChildren() do
				HouseServiceServer:ClearJob(lot)
			end
		end)
	end)

	PLS.PlayerAdded:Connect(function(Player)
		HouseServiceServer:LoadPlayer(Player)
	end)

	for _, player in PLS:GetPlayers() do
		task.spawn(function()
			HouseServiceServer:LoadPlayer(player)
		end)
	end

	PLS.PlayerRemoving:Connect(function(Player)
		lastReject[Player] = nil
		housesDone[Player] = nil
	end)

	remotes.Accept.OnServerEvent:Connect(function(Player, LotName, Index)
		local lot = getLot(Player, LotName)

		if lot and typeof(Index) == 'number' then
			HouseServiceServer:Accept(Player, lot, Index)
		end
	end)

	remotes.Reject.OnServerEvent:Connect(function(Player, LotName, Index)
		local lot = getLot(Player, LotName)

		if lot and typeof(Index) == 'number' then
			HouseServiceServer:Reject(Player, lot, Index)
		end
	end)

	remotes.Cancel.OnServerEvent:Connect(function(Player, LotName)
		local lot = getLot(Player, LotName)

		if lot then
			HouseServiceServer:Cancel(Player, lot)
		end
	end)

	remotes.Sell.OnServerEvent:Connect(function(Player, LotName)
		local lot = getLot(Player, LotName)

		if lot then
			HouseServiceServer:Sell(Player, lot)
		end
	end)

	remotes.Rent.OnServerEvent:Connect(function(Player, LotName)
		local lot = getLot(Player, LotName)

		if not lot then
			return
		end

		if lot:GetAttribute('State') == 'Rented' then
			HouseServiceServer:EndRent(Player, lot)
		else
			HouseServiceServer:StartRent(Player, lot)
		end
	end)

	task.spawn(function()
		local tick = 0

		while true do
			task.wait(JOB_CONFIGS.RentInterval / 2)
			tick += 1
			HouseServiceServer:PayRent(tick % 2 == 1)
		end
	end)
end

function HouseServiceServer:LoadPlayer(Player: Player)
	DAT_Server:waitForData(Player)

	if Player.Parent ~= PLS then
		return
	end

	local leaderstats = Instance.new('Folder')
	leaderstats.Name = 'leaderstats'

	local dirhams = Instance.new('IntValue')
	dirhams.Name = 'Dirhams'
	dirhams.Value = DAT_Server:get(Player, 'Dirhams')
	dirhams.Parent = leaderstats

	local houses = Instance.new('IntValue')
	houses.Name = 'Houses'
	houses.Value = DAT_Server:get(Player, 'Houses') or 0
	houses.Parent = leaderstats

	housesDone[Player] = houses
	leaderstats.Parent = Player

	DAT_Server:getChangedSignal(Player, 'Dirhams'):Connect(function(Value)
		dirhams.Value = Value
	end)
end

function HouseServiceServer:SetupLot(Lot: Instance)
	for _, story in BLD_UTILS.GetStories(Lot) do
		local builds = story:FindFirstChild('Builds') :: Folder

		builds.DescendantAdded:Connect(function()
			HouseServiceServer:Queue(Lot)
		end)

		builds.DescendantRemoving:Connect(function()
			HouseServiceServer:Queue(Lot)
		end)
	end

	Lot:GetAttributeChangedSignal('Level'):Connect(function()
		HouseServiceServer:Queue(Lot)
	end)

	HouseServiceServer:ClearJob(Lot)
end

function HouseServiceServer:Queue(Lot: Instance)
	if pending[Lot] then
		return
	end

	pending[Lot] = true

	task.delay(0.15, function()
		pending[Lot] = nil
		HouseServiceServer:Refresh(Lot)
	end)
end

local function getCash(Player: Player?): number
	local leaderstats = Player and Player:FindFirstChild('leaderstats')
	local dirhams = leaderstats and leaderstats:FindFirstChild('Dirhams') :: IntValue?

	return if dirhams then dirhams.Value else 500
end

function HouseServiceServer:MakeOffer(Lot: Instance, Taken: {[string]: boolean}, Slot: number): JOB_UTILS.Offer
	local level = Lot:GetAttribute('Level') or 1
	local plot = Lot.Parent and Lot.Parent.Parent
	local owner = plot and getOwner(plot)
	local houses = if owner and housesDone[owner] then housesDone[owner].Value else 0
	local cash = getCash(owner)
	local types = {}
	local styles = {}

	for id, config in STL_CONFIGS.Styles do
		if not Taken[id] and not config.Hidden then
			table.insert(styles, id)
		end
	end

	local styleId = pick(styles)
	local style = STL_CONFIGS.Styles[styleId]

	for id, config in JOB_CONFIGS.Types do
		if not config.Hidden and config.Level <= level and houses >= config.MinHouses and houses < (config.MaxHouses or math.huge) then
			table.insert(types, id)
		end
	end

	table.sort(types, function(A, B)
		return JOB_CONFIGS.Types[A].Order < JOB_CONFIGS.Types[B].Order
	end)

	local fit = 1

	for index, id in types do
		if JOB_UTILS.EstimateCost(id, styleId) <= cash then
			fit = index
		end
	end

	local safe = math.max(fit - 1, 1)

	while safe > 1 and JOB_UTILS.EstimateCost(types[safe], styleId) > cash * JOB_CONFIGS.SafeShare do
		safe -= 1
	end

	local stretch = fit

	if types[fit + 1] and JOB_UTILS.EstimateCost(types[fit + 1], styleId) <= cash * JOB_CONFIGS.StretchShare then
		stretch = fit + 1
	end

	local typeId = types[if Slot == 1 then safe elseif Slot == 2 then fit else stretch]
	local event = BNS_UTILS.GetEvent()
	local vip = event == 'Celebrity' and Slot == JOB_CONFIGS.OfferCount

	if vip then
		typeId = types[#types]
	elseif Slot == 2 and houses >= JOB_CONFIGS.Types.Renovation.MinHouses and random:NextNumber() < EVT_CONFIGS.RenovationChance then
		typeId = 'Renovation'
	end

	local pool = table.clone(style.Items)
	local items = {}

	for _ = 1, math.min(JOB_CONFIGS.Types[typeId].Items, #pool) do
		table.insert(items, table.remove(pool, random:NextInteger(1, #pool)) :: string)
	end

	local wishPool = {}
	local wishes = {}

	for id, wish in JOB_CONFIGS.Wishes do
		if wish.MinOrder <= JOB_CONFIGS.Types[typeId].Order then
			table.insert(wishPool, id)
		end
	end

	for _ = 1, math.min(JOB_CONFIGS.Types[typeId].Wishes + (if vip then 1 else 0), #wishPool) do
		table.insert(wishes, table.remove(wishPool, random:NextInteger(1, #wishPool)) :: string)
	end

	Taken[styleId] = true

	return {Style = styleId, Type = typeId, Client = pick(style.Clients), Items = table.concat(items, ','), Wishes = table.concat(wishes, ','), Tier = PRO_UTILS.GetTier(owner, typeId), Vip = vip}
end

function HouseServiceServer:RefreshAll()
	for _, plot in WKS.Plots:GetChildren() do
		for _, lot in plot:WaitForChild('Lots'):GetChildren() do
			if lot:GetAttribute('JobStyle') then
				HouseServiceServer:Queue(lot)
			elseif lot:GetAttribute('State') ~= 'Rented' then
				HouseServiceServer:NewOffers(lot)
			end
		end
	end
end

function HouseServiceServer:SetOffers(Lot: Instance, Offers: {JOB_UTILS.Offer})
	Lot:SetAttribute('Offers', HTS:JSONEncode(Offers))
end

function HouseServiceServer:NewOffers(Lot: Instance)
	local offers = {}
	local taken = {}

	for slot = 1, JOB_CONFIGS.OfferCount do
		table.insert(offers, HouseServiceServer:MakeOffer(Lot, taken, slot))
	end

	HouseServiceServer:SetOffers(Lot, offers)
end

function HouseServiceServer:ClearJob(Lot: Instance)
	for _, name in {'JobStyle', 'JobType', 'JobItems', 'JobWishes', 'JobClient', 'Family', 'Score', 'JobTier', 'JobVip', 'JobStart', 'JobSpeedEnds', 'JobSurprise', 'SurpriseAt', 'SurpriseRolled', 'Inspected', 'InspectedAt', 'Likes'} do
		Lot:SetAttribute(name, nil)
	end

	HouseServiceServer:NewOffers(Lot)
	HouseServiceServer:Refresh(Lot)
end

function HouseServiceServer:Accept(Player: Player, Lot: Instance, Index: number)
	if Lot:GetAttribute('JobStyle') or Lot:GetAttribute('State') == 'Rented' then
		return
	end

	local offer = if Index == 0 then {Style = 'Free', Type = 'Free', Client = pick(STL_CONFIGS.Styles.Free.Clients), Items = '', Wishes = ''} else JOB_UTILS.GetOffers(Lot)[Index]

	if not offer or not STL_CONFIGS.Styles[offer.Style] or not JOB_CONFIGS.Types[offer.Type] then
		return
	end

	if JOB_CONFIGS.Types[offer.Type].Renovation and hasBuilds(Lot) then
		notify(Player, 'BULLDOZE YOUR YARD FIRST TO FIX AN OLD HOUSE!', false)
		return
	end

	Lot:SetAttribute('JobStyle', offer.Style)
	Lot:SetAttribute('JobType', offer.Type)
	Lot:SetAttribute('JobItems', offer.Items)
	Lot:SetAttribute('JobWishes', offer.Wishes or '')
	Lot:SetAttribute('JobClient', offer.Client)
	Lot:SetAttribute('JobTier', if Index == 0 then 1 else PRO_UTILS.GetTier(Player, offer.Type))
	Lot:SetAttribute('JobVip', offer.Vip == true)
	Lot:SetAttribute('JobStart', WKS:GetServerTimeNow())
	Lot:SetAttribute('Offers', nil)

	if BNS_UTILS.GetEvent() == 'SpeedBuild' then
		Lot:SetAttribute('JobSpeedEnds', WKS:GetServerTimeNow() + EVT_CONFIGS.Timed.SpeedBuild.Limit)
	end

	if JOB_CONFIGS.Types[offer.Type].Renovation then
		clearBuilds(Lot)
		buildRenovation(Player, Lot)
	end

	HouseServiceServer:Refresh(Lot)
	ANL_SSignals.Track:Fire(Player, 'JobTaken', 1, Lot.Name)

	if Index == 0 then
		notify(Player, 'FREE BUILD! MAKE ANYTHING YOU WANT!', true)
	else
		notify(Player, 'YAY! '..string.upper(offer.Client)..' IS COUNTING ON YOU!', true)
	end
end

function HouseServiceServer:Reject(Player: Player, Lot: Instance, Index: number)
	if Lot:GetAttribute('JobStyle') or os.clock() - (lastReject[Player] or 0) < JOB_CONFIGS.RejectCooldown then
		return
	end

	local offers = JOB_UTILS.GetOffers(Lot)

	if not offers[Index] then
		return
	end

	local taken = {}

	for _, offer in offers do
		taken[offer.Style] = true
	end

	lastReject[Player] = os.clock()
	offers[Index] = HouseServiceServer:MakeOffer(Lot, taken, Index)

	HouseServiceServer:SetOffers(Lot, offers)
end

function HouseServiceServer:Cancel(Player: Player, Lot: Instance)
	if not Lot:GetAttribute('JobStyle') or Lot:GetAttribute('State') == 'Rented' then
		return
	end

	local client = Lot:GetAttribute('JobClient') or ''

	HouseServiceServer:ClearJob(Lot)

	notify(Player, string.upper(client)..' WAVES BYE! PICK A NEW CLIENT!', true)
end

function HouseServiceServer:Refresh(Lot: Instance)
	if not Lot.Parent then
		return
	end

	local style = JOB_UTILS.GetStyle(Lot)
	local jobType = JOB_UTILS.GetType(Lot)

	if not style or not jobType then
		Lot:SetAttribute('Complete', false)
		Lot:SetAttribute('Value', 0)
		Lot:SetAttribute('Stars', 0)
		Lot:SetAttribute('Score', 0)
		Lot:SetAttribute('Rent', 0)
		colorBoard(Lot, IDLE_COLORS)
		return
	end

	local _, complete, value, _, _, stars, _, report = JOB_UTILS.Evaluate(Lot)
	local plot = Lot.Parent and Lot.Parent.Parent
	local owner = plot and getOwner(plot)

	if complete and Lot:GetAttribute('Complete') ~= true and owner then
		RPS.Remotes.InterfaceService.Celebrate:FireClient(owner, 'HOUSE DONE!', 'GO TO THE BOARD TO SELL OR RENT IT!')
		ANL_SSignals.Track:Fire(owner, 'HouseFinished', 1, Lot.Name)
	end

	Lot:SetAttribute('Complete', complete)
	Lot:SetAttribute('Value', value)
	Lot:SetAttribute('Stars', stars)
	Lot:SetAttribute('Score', if report then report.Score else 0)
	Lot:SetAttribute('Rent', JOB_UTILS.GetRent(value))
	colorBoard(Lot, style.Colors)
end

function HouseServiceServer:Sell(Player: Player, Lot: Instance)
	if not ownsLot(Player, Lot) then
		return
	end

	HouseServiceServer:Refresh(Lot)

	if Lot:GetAttribute('Complete') ~= true then
		notify(Player, 'FINISH THE JOB ON THE BOARD FIRST!', false)
		return
	end

	local value = Lot:GetAttribute('Value') :: number

	if Player:GetAttribute('PassVIP') == true then
		value = math.floor(value * (1 + STR_CONFIGS.VipSellBonus))
	end

	local stars = Lot:GetAttribute('Stars') or 0
	local score = Lot:GetAttribute('Score') or 0
	local client = Lot:GetAttribute('Family') or Lot:GetAttribute('JobClient')

	if Lot:GetAttribute('State') == 'Rented' then
		Lot:SetAttribute('State', nil)
		HSE_SSignals.RentEnded:Fire(Lot)
	end

	complete(Player, Lot)
	clearBuilds(Lot)
	local paid = reward(Player, value, 'Sell')
	addHouse(Player)
	ANL_SSignals.Track:Fire(Player, 'HouseSold', paid, Lot.Name)
	ANL_SSignals.Track:Fire(Player, 'HouseCashedIn', 1, Lot.Name)

	RPS.Remotes.InterfaceService.Celebrate:FireClient(Player, 'SOLD! '..string.rep('\u{2B50}', stars), 'SCORE '..score..'/100  +'..INT_UTILS.FormatNumber(paid)..' DIRHAMS FROM '..string.upper(tostring(client)))

	HouseServiceServer:ClearJob(Lot)
end

function HouseServiceServer:StartRent(Player: Player, Lot: Instance)
	if not ownsLot(Player, Lot) then
		return
	end

	HouseServiceServer:Refresh(Lot)

	local style = JOB_UTILS.GetStyle(Lot)
	local jobType = JOB_UTILS.GetType(Lot)

	if Lot:GetAttribute('Complete') ~= true or not style or not jobType then
		notify(Player, 'FINISH THE JOB ON THE BOARD FIRST!', false)
		return
	end

	local family = pick(style.Families)

	Lot:SetAttribute('Family', family)
	Lot:SetAttribute('State', 'Rented')

	HSE_SSignals.RentStarted:Fire(Lot :: Model, jobType.Residents)
	HouseServiceServer:Refresh(Lot)
	complete(Player, Lot)
	addHouse(Player)
	ANL_SSignals.Track:Fire(Player, 'HouseRented', Lot:GetAttribute('Rent') or 0, Lot.Name)
	ANL_SSignals.Track:Fire(Player, 'HouseCashedIn', 1, Lot.Name)

	RPS.Remotes.InterfaceService.Celebrate:FireClient(Player, 'MOVED IN!', 'THE '..string.upper(family)..' FAMILY LOVES IT!')
end

function HouseServiceServer:EndRent(Player: Player, Lot: Instance)
	if not ownsLot(Player, Lot) or Lot:GetAttribute('State') ~= 'Rented' then
		return
	end

	local family = Lot:GetAttribute('Family') or ''

	Lot:SetAttribute('State', nil)
	HSE_SSignals.RentEnded:Fire(Lot :: Model)
	HouseServiceServer:Refresh(Lot)

	notify(Player, 'THE '..string.upper(family)..' FAMILY MOVED OUT. BYE BYE!', true)
end

local function getRent(Plot: Instance): number
	local total = 0

	for _, lot in Plot:WaitForChild('Lots'):GetChildren() do
		if lot:GetAttribute('State') == 'Rented' then
			total += lot:GetAttribute('Rent') or 0
		end
	end

	return total
end

function HouseServiceServer:PayRent(FastOnly: boolean?)
	for _, plot in WKS.Plots:GetChildren() do
		local owner = getOwner(plot)

		if owner and (not FastOnly or owner:GetAttribute('PassFastRent') == true) then
			local total = getRent(plot)

			if total > 0 then
				local paid = reward(owner, total, 'Rent')
				notify(owner, 'RENT DAY! +'..INT_UTILS.FormatNumber(paid)..' DIRHAMS', true)
			end
		end
	end
end

function HouseServiceServer:PayRentFor(Player: Player, Days: number): number
	local plot = PLT_Server:GetPlot(Player)

	if not plot then
		return 0
	end

	local total = getRent(plot) * Days

	return if total > 0 then reward(Player, total, 'Rent') else 0
end

function HouseServiceServer:NewOffersFor(Player: Player): number
	local plot = PLT_Server:GetPlot(Player)
	local count = 0

	if plot then
		for _, lot in (plot:FindFirstChild('Lots') :: Folder):GetChildren() do
			if lot:GetAttribute('Unlocked') == true and not lot:GetAttribute('JobStyle') and lot:GetAttribute('State') ~= 'Rented' then
				HouseServiceServer:NewOffers(lot)
				count += 1
			end
		end
	end

	return count
end

return HouseServiceServer
