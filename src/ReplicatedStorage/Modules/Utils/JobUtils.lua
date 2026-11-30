--!strict
local JobUtils = {}

local HTS = game:GetService('HttpService')
local RPS = game:GetService('ReplicatedStorage')

local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local FRN_CONFIGS = require(RPS.Modules.Configs.FurnitureConfigs)
local JOB_CONFIGS = require(RPS.Modules.Configs.JobConfigs)
local STL_CONFIGS = require(RPS.Modules.Configs.StyleConfigs)
local RMS_CONFIGS = require(RPS.Modules.Configs.RoomConfigs)
local EVT_CONFIGS = require(RPS.Modules.Configs.EventConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local PRO_CONFIGS = require(RPS.Modules.Configs.ProfessionConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local RMS_UTILS = require(RPS.Modules.Utils.RoomUtils)
local BNS_UTILS = require(RPS.Modules.Utils.BonusUtils)

export type Line = {
	Text: string,
	Done: boolean,
	Bonus: boolean?
}

export type Offer = {
	Style: string,
	Type: string,
	Client: string,
	Items: string,
	Wishes: string?,
	Tier: number?,
	Vip: boolean?
}

export type Aspect = {
	Id: string,
	Name: string,
	Score: number,
	Weight: number,
	Reason: string,
	Tip: string
}

export type Report = {
	Score: number,
	Aspects: {Aspect},
	Rooms: {[string]: number},
	Closed: number,
	Bonuses: {BNS_UTILS.Bonus}?
}

type Context = {[string]: any}

local BEDS = RMS_CONFIGS.Kinds[1].Items

local function joinNames(Configs: {[string]: {[string]: any}}, Ids: {string}): string
	local names = {}

	for _, id in Ids do
		local config = Configs[id]

		if config then
			table.insert(names, string.upper(config.Name))
		end
	end

	return table.concat(names, ' OR ')
end

local function countLine(Name: string, Count: number, Needed: number): Line
	return {
		Text = Name..': '..math.min(Count, Needed)..'/'..Needed,
		Done = Count >= Needed
	}
end

local function percent(Value: number): string
	return math.floor(Value * 100 + 0.5)..'%'
end

local function countOf(Owned: {[string]: number}, Ids: {string}): number
	local total = 0

	for _, id in Ids do
		total += Owned[id] or 0
	end

	return total
end

local WISH_CHECKS: {[string]: (Context) -> boolean} = {
	SecondFloor = function(Ctx) return Ctx.Stories >= 2 end,
	Office = function(Ctx) return (Ctx.Kinds.Office or 0) > 0 end,
	Playroom = function(Ctx) return (Ctx.Kinds.Playroom or 0) > 0 end,
	Gym = function(Ctx) return (Ctx.Kinds.Gym or 0) > 0 end,
	Laundry = function(Ctx) return (Ctx.Kinds.Laundry or 0) > 0 end,
	GameRoom = function(Ctx) return (Ctx.Kinds.GameRoom or 0) > 0 end,
	Garage = function(Ctx) return (Ctx.Kinds.Garage or 0) > 0 end,
	Garden = function(Ctx) return Ctx.Yard >= 3 end,
	Bright = function(Ctx) return Ctx.BrightShare >= RMS_CONFIGS.Bright end,
	Windows = function(Ctx) return Ctx.Windows >= Ctx.Type.Windows + 2 end,
	Pet = function(Ctx) return countOf(Ctx.Owned, RMS_CONFIGS.Pets) > 0 end,
	Fancy = function(Ctx) return Ctx.Fancy >= 3 end,
	Library = function(Ctx) return countOf(Ctx.Owned, JOB_CONFIGS.Shelves) >= 2 end,
	Elevator = function(Ctx) return (Ctx.Owned.Elevator or 0) > 0 end,
	Plants = function(Ctx) return countOf(Ctx.Owned, JOB_CONFIGS.Plants) >= 4 end,
	Twins = function(Ctx) return (Ctx.Kinds.Bedroom or 0) >= (Ctx.Type.Rooms.Bedroom or 0) + 1 end
}

function JobUtils.GetStyle(Lot: Instance): {[string]: any}?
	return STL_CONFIGS.Styles[Lot:GetAttribute('JobStyle') :: any]
end

function JobUtils.GetType(Lot: Instance): {[string]: any}?
	return JOB_CONFIGS.Types[Lot:GetAttribute('JobType') :: any]
end

function JobUtils.IsFree(Lot: Instance): boolean
	return Lot:GetAttribute('JobType') == 'Free'
end

function JobUtils.GetItems(Lot: Instance): {string}
	local items = Lot:GetAttribute('JobItems')

	if typeof(items) ~= 'string' or items == '' then
		return {}
	end

	return string.split(items, ',')
end

function JobUtils.GetWishes(Lot: Instance): {string}
	local wishes = Lot:GetAttribute('JobWishes')

	if typeof(wishes) ~= 'string' or wishes == '' then
		return {}
	end

	return string.split(wishes, ',')
end

function JobUtils.GetBeds(Lot: Instance): {string}
	local style = JobUtils.GetStyle(Lot)

	if style and style.Bed ~= 'Bed' then
		return {style.Bed}
	end

	return BEDS
end

function JobUtils.GetOffers(Lot: Instance): {Offer}
	local ok, offers = pcall(function()
		return HTS:JSONDecode(Lot:GetAttribute('Offers') or '[]')
	end)

	return if ok and typeof(offers) == 'table' then offers else {}
end

function JobUtils.GetNeededItems(Lot: Instance): {string}
	if not JobUtils.GetStyle(Lot) or JobUtils.IsFree(Lot) then
		return {}
	end

	local needed = JobUtils.GetItems(Lot)

	for _, id in JobUtils.GetBeds(Lot) do
		if not table.find(needed, id) then
			table.insert(needed, id)
		end
	end

	return needed
end

function JobUtils.GetRent(Value: number): number
	return math.floor(Value * JOB_CONFIGS.RentShare)
end

local function gather(Lot: Instance, Style: {[string]: any}, JobType: {[string]: any}): Context
	local ctx: Context = {
		Type = JobType,
		Spent = 0,
		Walls = 0, StyleWalls = 0, Doors = 0, Windows = 0, Fancy = 0,
		Tiles = 0, StyleTiles = 0, TopTiles = 0, Covered = 0,
		Furnishings = 0, Owned = {}, Categories = {}, Distinct = 0,
		Kinds = {}, Closed = 0, Rooms = {},
		Bright = 0, Dark = 0, BrightShare = 0,
		Stories = 0, Yard = 0,
		WallLooks = {}, FloorLooks = {}
	}

	for _, story in BLD_UTILS.GetStories(Lot) do
		local above = BLD_UTILS.GetNeighbor(story, 1)
		local storyTiles = 0

		for _, wall in BLD_UTILS.GetFolder(story, 'Walls'):GetChildren() do
			local materialId = BLD_UTILS.GetMaterialId(wall)
			local opening = wall:GetAttribute('Category') == 'Openings' and BLD_CONFIGS.Openings[wall:GetAttribute('Id') :: any]

			ctx.Walls += 1
			ctx.Spent += wall:GetAttribute('Cost') or 0

			if typeof(materialId) == 'string' then
				ctx.WallLooks[materialId] = (ctx.WallLooks[materialId] or 0) + 1

				if table.find(Style.Walls, materialId) then
					ctx.StyleWalls += 1
				end
			end

			if opening and opening.Kind == 'Door' then
				ctx.Doors += 1
			elseif opening and opening.Kind == 'Window' then
				ctx.Windows += 1
			end

			if opening and opening.Order > 1 then
				ctx.Fancy += 1
			end
		end

		for _, floor in BLD_UTILS.GetFolder(story, 'Floors'):GetChildren() do
			local id = floor:GetAttribute('Id')

			ctx.Tiles += 1
			storyTiles += 1
			ctx.Spent += floor:GetAttribute('Cost') or 0

			if typeof(id) == 'string' then
				ctx.FloorLooks[id] = (ctx.FloorLooks[id] or 0) + 1

				if table.find(Style.Floors, id) then
					ctx.StyleTiles += 1
				end
			end

			if not above or not BLD_UTILS.HasFloor(above, floor.Name) then
				ctx.TopTiles += 1

				if BLD_UTILS.HasRoof(story, floor.Name) then
					ctx.Covered += 1
				end
			end
		end

		for _, roof in BLD_UTILS.GetFolder(story, 'Roofs'):GetChildren() do
			ctx.Spent += roof:GetAttribute('Cost') or 0
		end

		for _, furniture in BLD_UTILS.GetFolder(story, 'Furniture'):GetChildren() do
			local id = furniture:GetAttribute('Id')
			local item = FRN_CONFIGS.Items[id :: any]

			ctx.Furnishings += 1
			ctx.Spent += furniture:GetAttribute('Cost') or 0

			if typeof(id) == 'string' then
				if not ctx.Owned[id] then
					ctx.Distinct += 1
				end

				ctx.Owned[id] = (ctx.Owned[id] or 0) + 1
			end

			if item then
				ctx.Categories[item.Category] = true

				if item.Category == 'Yard' then
					ctx.Yard += 1
				end
			end
		end

		if storyTiles > 0 then
			ctx.Stories += 1
		end

		local rooms = RMS_UTILS.GetRooms(story)
		local light = RMS_UTILS.GetLighting(story, rooms)

		for _, room in rooms do
			if room.Enclosed and #room.Cells >= 2 then
				ctx.Closed += 1
				table.insert(ctx.Rooms, room)

				if room.Kind then
					ctx.Kinds[room.Kind] = (ctx.Kinds[room.Kind] or 0) + 1
				end
			end
		end

		for _, value in light do
			if value >= RMS_CONFIGS.Bright then
				ctx.Bright += 1
			elseif value < RMS_CONFIGS.Dim then
				ctx.Dark += 1
			end
		end
	end

	ctx.BrightShare = if ctx.Tiles > 0 then ctx.Bright / ctx.Tiles else 0

	return ctx
end

local function dominant(Looks: {[string]: number}, Configs: {[string]: any}): (string, number)
	local best, most, total = '', 0, 0

	for id, count in Looks do
		total += count

		if count > most then
			best, most = id, count
		end
	end

	local config = Configs[best]

	return if config then string.upper(config.Name) else 'MIXED', if total > 0 then most / total else 0
end

local function rate(Lot: Instance, Ctx: Context, Style: {[string]: any}, JobType: {[string]: any}, Free: boolean, Wishes: {string}, WishesMet: number): Report
	local aspects: {Aspect} = {}
	local scores: {[string]: {number | string}} = {}
	local expected = if Free then 30 else JobType.Tiles
	local tiles = Ctx.Tiles

	local ratio = tiles / math.max(expected, 1)
	scores.Size = {math.min(10, ratio * 6.25), tiles..' TILES ON '..math.max(Ctx.Stories, 1)..(if Ctx.Stories > 1 then ' FLOORS' else ' FLOOR')..(if Free then '' else ' (ASKED FOR '..expected..')'), 'BUILD MORE FLOOR SPACE'}

	local kindNames = {}
	local distinctKinds = 0

	for _, kind in RMS_CONFIGS.Kinds do
		local count = Ctx.Kinds[kind.Id]

		if count then
			distinctKinds += 1
			table.insert(kindNames, string.upper(kind.Name)..(if count > 1 then ' x'..count else ''))
		end
	end

	local roomReason = if Ctx.Closed == 0 then 'NO CLOSED ROOMS YET' else Ctx.Closed..' CLOSED ROOMS'..(if #kindNames > 0 then ': '..table.concat(kindNames, ', ') else ', BUT NONE HAVE A PURPOSE')
	scores.Rooms = {math.min(10, Ctx.Closed * 1.5 + distinctKinds * 1.5), roomReason, 'SPLIT THE HOUSE INTO ROOMS WITH WALLS AND DOORS'}

	local wanted = math.max(tiles / 5, 1)
	scores.Furniture = {math.min(10, Ctx.Furnishings / wanted * 10), Ctx.Furnishings..' ITEMS FOR '..tiles..' TILES', 'ADD MORE FURNITURE'}

	local categories = 0

	for _ in Ctx.Categories do
		categories += 1
	end

	scores.Variety = {math.min(10, Ctx.Distinct * 0.6 + categories * 0.8), Ctx.Distinct..' DIFFERENT ITEMS IN '..categories..' CATEGORIES', 'MIX DIFFERENT KINDS OF FURNITURE'}

	local darkShare = if tiles > 0 then Ctx.Dark / tiles else 1
	scores.Lighting = {math.clamp(Ctx.BrightShare * 10 - darkShare * 3, 0, 10), percent(Ctx.BrightShare)..' BRIGHT, '..Ctx.Dark..' DARK TILES', 'ADD LAMPS OR WINDOWS TO DARK ROOMS'}

	local coverage = if Ctx.TopTiles > 0 then Ctx.Covered / Ctx.TopTiles else 0
	scores.Roof = {coverage * 10, percent(coverage)..' OF THE HOUSE HAS A ROOF', 'PUT A ROOF ON TOP'}

	local windowShare = math.min(1, Ctx.Windows / math.max(Ctx.Closed, 1))
	local openings = (if Ctx.Doors > 0 then 4 else 0) + windowShare * 4 + math.min(Ctx.Fancy, 4) / 2
	scores.Openings = {openings, Ctx.Doors..' DOORS, '..Ctx.Windows..' WINDOWS, '..Ctx.Fancy..' FANCY', 'ADD A WINDOW TO EVERY ROOM'}

	if Free then
		local wallName, wallShare = dominant(Ctx.WallLooks, BLD_CONFIGS.Walls)
		local floorName, floorShare = dominant(Ctx.FloorLooks, BLD_CONFIGS.Floors)

		scores.Style = {math.min(10, (wallShare + floorShare) / 2 * 12), 'MOSTLY '..wallName..' WALLS AND '..floorName..' FLOORS', 'MATCH YOUR WALLS AND FLOORS'}
	else
		local match = ((if Ctx.Walls > 0 then Ctx.StyleWalls / Ctx.Walls else 0) + (if tiles > 0 then Ctx.StyleTiles / tiles else 0)) / 2
		scores.Style = {match * 10, percent(match)..' '..string.upper(Style.Name)..' STYLE', 'USE MORE OF THE CLIENT\'S WALLS AND FLOORS'}
	end

	if #Wishes > 0 then
		scores.Extras = {WishesMet / #Wishes * 10, WishesMet..'/'..#Wishes..' WISHES COME TRUE', 'MAKE THE CLIENT\'S WISHES COME TRUE'}
	else
		local plants = countOf(Ctx.Owned, JOB_CONFIGS.Plants)
		local curb = Ctx.Yard + plants + countOf(Ctx.Owned, RMS_CONFIGS.Pets) + math.max(Ctx.Stories - 1, 0) * 2

		scores.Extras = {math.min(10, curb * 1.5), Ctx.Yard..' YARD ITEMS, '..plants..' PLANTS', 'DECORATE THE YARD WITH PLANTS AND FUN STUFF'}
	end

	local total = 0

	for _, config in JOB_CONFIGS.Aspects do
		local entry = scores[config.Id]
		local score = math.floor((entry[1] :: number) * 10 + 0.5) / 10

		total += score / 10 * config.Weight

		table.insert(aspects, {Id = config.Id, Name = config.Name, Score = score, Weight = config.Weight, Reason = entry[2] :: string, Tip = entry[3] :: string})
	end

	return {Score = math.floor(total + 0.5), Aspects = aspects, Rooms = Ctx.Kinds, Closed = Ctx.Closed}
end

function JobUtils.CountOld(Lot: Instance): {Walls: number, Floors: number, Junk: number}
	local old = {Walls = 0, Floors = 0, Junk = 0}

	for _, story in BLD_UTILS.GetStories(Lot) do
		for _, item in BLD_UTILS.GetFolder(story, 'Walls'):GetChildren() do
			if item:GetAttribute('Id') == 'OldWall' or item:GetAttribute('WallId') == 'OldWall' then
				old.Walls += 1
			end
		end

		for _, item in BLD_UTILS.GetFolder(story, 'Floors'):GetChildren() do
			if item:GetAttribute('Id') == 'OldFloor' then
				old.Floors += 1
			end
		end

		for _, item in BLD_UTILS.GetFolder(story, 'Furniture'):GetChildren() do
			if item:GetAttribute('Id') == 'JunkPile' then
				old.Junk += 1
			end
		end
	end

	return old
end

function JobUtils.Evaluate(Lot: Instance): ({Line}, boolean, number, number, number, number, string, Report?)
	local style = JobUtils.GetStyle(Lot)
	local jobType = JobUtils.GetType(Lot)

	if not style or not jobType then
		return {}, false, 0, 0, 0, 0, '', nil
	end

	local free = JobUtils.IsFree(Lot)
	local ctx = gather(Lot, style, jobType)
	local wishes = JobUtils.GetWishes(Lot)
	local lines: {Line} = {}
	local met = 0

	if free then
		table.insert(lines, countLine('FLOOR TILES', ctx.Tiles, jobType.Tiles))
		table.insert(lines, countLine('CLOSED ROOMS', ctx.Closed, 1))
		table.insert(lines, countLine('DOORS', ctx.Doors, 1))
	else
		table.insert(lines, countLine('FLOOR TILES', ctx.Tiles, jobType.Tiles))
		table.insert(lines, {Text = 'WALLS: '..joinNames(BLD_CONFIGS.Walls, style.Walls), Done = ctx.Walls > 0 and ctx.StyleWalls / ctx.Walls >= JOB_CONFIGS.StyleShare})
		table.insert(lines, {Text = 'FLOOR: '..joinNames(BLD_CONFIGS.Floors, style.Floors), Done = ctx.Tiles > 0 and ctx.StyleTiles / ctx.Tiles >= JOB_CONFIGS.StyleShare})

		if jobType.Doors > 0 then
			table.insert(lines, countLine('DOORS', ctx.Doors, jobType.Doors))
		end

		if jobType.Windows > 0 then
			table.insert(lines, countLine('WINDOWS', ctx.Windows, jobType.Windows))
		end

		if jobType.Stories > 1 then
			table.insert(lines, countLine('FLOORS (STORIES)', ctx.Stories, jobType.Stories))
		end

		for _, kind in RMS_CONFIGS.Kinds do
			local needed = jobType.Rooms[kind.Id]

			if needed then
				table.insert(lines, countLine(string.upper(kind.Name)..(if needed > 1 then 'S' else ''), ctx.Kinds[kind.Id] or 0, needed))
			end
		end

		if not jobType.Rooms.Bedroom then
			local bedName = if style.Bed ~= 'Bed' then string.upper(FRN_CONFIGS.Items[style.Bed].Name) else 'A BED'

			table.insert(lines, {Text = bedName, Done = countOf(ctx.Owned, JobUtils.GetBeds(Lot)) > 0})
		end

		for _, id in JobUtils.GetItems(Lot) do
			local config = FRN_CONFIGS.Items[id]

			if config then
				table.insert(lines, {Text = string.upper(config.Name), Done = ctx.Owned[id] ~= nil})
			end
		end

		for _, wishId in wishes do
			local wish = JOB_CONFIGS.Wishes[wishId]
			local check = WISH_CHECKS[wishId]

			if wish and check then
				local done = check(ctx)

				if done then
					met += 1
				end

				table.insert(lines, {Text = 'WISH: '..wish.Text, Done = done})
			end
		end

		if jobType.Renovation then
			local old = JobUtils.CountOld(Lot)

			table.insert(lines, {Text = 'FIX OLD WALLS ('..old.Walls..' LEFT)', Done = old.Walls == 0})
			table.insert(lines, {Text = 'FIX OLD FLOORS ('..old.Floors..' LEFT)', Done = old.Floors == 0})
			table.insert(lines, {Text = 'CLEAR THE JUNK ('..old.Junk..' LEFT)', Done = old.Junk == 0})
		end
	end

	local surpriseDone = false
	local surprise = Lot:GetAttribute('JobSurprise')

	if typeof(surprise) == 'string' and WISH_CHECKS[surprise] and EVT_CONFIGS.Surprises[surprise] then
		surpriseDone = WISH_CHECKS[surprise](ctx)
		table.insert(lines, {Text = 'SURPRISE: '..EVT_CONFIGS.Surprises[surprise].Short, Done = surpriseDone, Bonus = true})
	end

	local complete = true

	for _, line in lines do
		if not line.Done and not line.Bonus then
			complete = false
		end
	end

	local report = rate(Lot, ctx, style, jobType, free, wishes, met)
	local stars = math.clamp(math.floor(report.Score / 18), 0, 5)
	local multiplier = JOB_CONFIGS.SellMultiplier + stars * JOB_CONFIGS.StarMultiplier
	local bonus = if free then ctx.Tiles * JOB_CONFIGS.FreeTileBonus * stars else jobType.Bonus * (1 + stars * JOB_CONFIGS.StarBonus)
	local weakest: Aspect? = nil

	for _, aspect in report.Aspects do
		if not weakest or aspect.Weight * (10 - aspect.Score) > weakest.Weight * (10 - weakest.Score) then
			weakest = aspect
		end
	end

	local tip = if stars >= 5 or not weakest then 'PERFECT HOUSE! EVERYONE LOVES IT!' else 'NEXT STAR: '..weakest.Tip

	local bonuses = BNS_UTILS.Get(Lot, report.Aspects, surpriseDone)
	local factor = 1

	for _, extra in bonuses do
		factor *= extra.Value
	end

	report.Bonuses = bonuses

	return lines, complete, math.floor((ctx.Spent * multiplier + bonus) * factor), ctx.Spent, multiplier, stars, tip, report
end

function JobUtils.EstimateCost(TypeId: string, StyleId: string): number
	local jobType = JOB_CONFIGS.Types[TypeId]
	local style = STL_CONFIGS.Styles[StyleId]

	if not jobType or not style then
		return 0
	end

	local function average(Configs: {[string]: any}, Ids: {string}, Fallback: number): number
		local total, count = 0, 0

		for _, id in Ids do
			if Configs[id] then
				total += Configs[id].Cost
				count += 1
			end
		end

		return if count > 0 then total / count else Fallback
	end

	local rooms = 0

	for _, count in jobType.Rooms do
		rooms += count
	end

	local side = math.ceil(math.sqrt(jobType.Tiles))
	local bed = FRN_CONFIGS.Items[style.Bed]

	return math.floor((side * 4 + rooms * side * 0.6) * average(BLD_CONFIGS.Walls, style.Walls, 10)
		+ jobType.Tiles * average(BLD_CONFIGS.Floors, style.Floors, 8)
		+ (jobType.Doors + rooms) * BLD_CONFIGS.Doors.Door.Cost
		+ jobType.Windows * BLD_CONFIGS.Windows.Window.Cost
		+ (if bed then bed.Cost else 300)
		+ rooms * 220
		+ jobType.Items * average(FRN_CONFIGS.Items, style.Items, 120))
end

-- what a client job should pay, from a 1-star to a 5-star house (shown on the job board)
function JobUtils.EstimatePay(Lot: Instance, TypeId: string, StyleId: string, Tier: number?, Vip: boolean?): (number, number)
	local jobType = JOB_CONFIGS.Types[TypeId]

	if not jobType then
		return 0, 0
	end

	local cost = JobUtils.EstimateCost(TypeId, StyleId)
	local factor = 1
	local road = PLT_CONFIGS.Roads[Lot:GetAttribute('Segment') or 1]
	local tier = PRO_CONFIGS.Tiers[Tier or 1]

	if road and road.Bonus then
		factor *= 1 + road.Bonus
	end

	if tier then
		factor *= tier.Bonus
	end

	if Vip then
		factor *= EVT_CONFIGS.Timed.Celebrity.Bonus
	end

	local function pay(Stars: number): number
		local value = cost * (JOB_CONFIGS.SellMultiplier + Stars * JOB_CONFIGS.StarMultiplier) + jobType.Bonus * (1 + Stars * JOB_CONFIGS.StarBonus)

		return math.floor(value * factor / 10) * 10
	end

	return pay(1), pay(5)
end

return JobUtils
