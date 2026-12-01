--!strict
local SaveServiceServer = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local WKS = game:GetService('Workspace')

local DAT_Server = require(RPS.Modules.Packages.DataService).server
local PLT_SSignals = require(SSG.Modules.Services.PlotService.PlotServerSignals)
local HSE_SSignals = require(SSG.Modules.Services.HouseService.HouseServerSignals)
local PLT_Server = require(SSG.Modules.Services.PlotService.PlotServiceServer)
local HSE_Server = require(SSG.Modules.Services.HouseService.HouseServiceServer)
local FRN_Server = require(SSG.Modules.Services.FurnitureService.FurnitureServiceServer)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local FRN_CONFIGS = require(RPS.Modules.Configs.FurnitureConfigs)
local JOB_CONFIGS = require(RPS.Modules.Configs.JobConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local FRN_UTILS = require(RPS.Modules.Utils.FurnitureUtils)

local VERSION = 1
local SNAPSHOT_EVERY = 20
local FORCE_SAVE_EVERY = 120

local JOB_KEYS = {'JobStyle', 'JobType', 'JobItems', 'JobWishes', 'JobClient', 'JobTier', 'JobVip', 'JobSurprise', 'SurpriseRolled', 'Inspected', 'Family', 'State'}
local CELL_FOLDERS = {Floors = 'F', Roofs = 'R'}

local cache: {[Player]: {[string]: any}} = {}
local restoring: {[Player]: boolean} = {}
local loaded: {[Player]: boolean} = {}
local paidAway: {[Player]: boolean} = {}

-- rent the tenants paid while the player was offline, paid once per session
local function payAway(Player: Player, SavedAt: any)
	local rules = JOB_CONFIGS.OfflineRent

	if paidAway[Player] or typeof(SavedAt) ~= 'number' then
		return
	end

	paidAway[Player] = true

	local away = os.time() - SavedAt

	if away < rules.MinMinutes * 60 then
		return
	end

	local ticks = math.min(away, rules.MaxHours * 3600) / JOB_CONFIGS.RentInterval * rules.Share
	local paid = HSE_Server:PayRentFor(Player, ticks)

	if paid > 0 then
		local hours = math.floor(math.min(away, rules.MaxHours * 3600) / 3600)
		local time = if hours >= 1 then hours..(if hours == 1 then ' HOUR' else ' HOURS') else math.floor(away / 60)..' MINUTES'

		RPS.Remotes.InterfaceService.Notify:FireClient(Player, 'YOUR TENANTS PAID +'..paid..' DIRHAMS WHILE YOU WERE AWAY ('..time..')!', Color3.fromRGB(90, 255, 120))
	end
end

local function ready(Player: Player): boolean
	return loaded[Player] == true and Player.Parent == PLS and DAT_Server:hasProfile(Player)
end

local function getRotation(Story: Instance, Furniture: Instance): number
	local area = GRD_UTILS.GetArea(Story)
	local relative = area.CFrame:ToObjectSpace((Furniture :: Model):GetPivot())
	local _, yaw = relative:ToOrientation()

	return math.round(yaw / (math.pi / 2)) % 4
end

local function serializeLot(Lot: Instance): {[string]: any}
	local entry = {Level = Lot:GetAttribute('Level') or 1, Job = {}, Items = {}, Ceilings = {}}

	for _, key in JOB_KEYS do
		local value = Lot:GetAttribute(key)

		if value ~= nil then
			entry.Job[key] = value
		end
	end

	for _, story in BLD_UTILS.GetStories(Lot) do
		local index = GRD_UTILS.GetStory(story)

		entry.Ceilings[tostring(index)] = BLD_UTILS.GetCeiling(story)

		for folderName, code in CELL_FOLDERS do
			for _, item in BLD_UTILS.GetFolder(story, folderName):GetChildren() do
				table.insert(entry.Items, {index, code, item.Name, item:GetAttribute('Id'), item:GetAttribute('Cost') or 0, BLD_UTILS.GetLookData(item)})
			end
		end

		for _, item in BLD_UTILS.GetFolder(story, 'Walls'):GetChildren() do
			if item:GetAttribute('Category') == 'Openings' then
				table.insert(entry.Items, {index, 'O', item.Name, item:GetAttribute('Id'), item:GetAttribute('Cost') or 0, item:GetAttribute('WallId'), BLD_UTILS.GetLookData(item)})
			else
				table.insert(entry.Items, {index, 'W', item.Name, item:GetAttribute('Id'), item:GetAttribute('Cost') or 0, BLD_UTILS.GetLookData(item) or false, BLD_UTILS.GetRise(item)})
			end
		end

		for _, item in BLD_UTILS.GetFolder(story, 'Furniture'):GetChildren() do
			local x, z = item:GetAttribute('LocalX'), item:GetAttribute('LocalZ')

			if typeof(x) == 'number' and typeof(z) == 'number' then
				table.insert(entry.Items, {index, 'U', item:GetAttribute('Id'), item:GetAttribute('Cost') or 0, x, z, getRotation(story, item), BLD_UTILS.GetLookData(item)})
			end
		end
	end

	return entry
end

local function serializePlot(Plot: Instance): {[string]: any}
	local street = {Version = VERSION, Road = Plot:GetAttribute('RoadLevel') or 1, Lots = {}, SavedAt = os.time()}

	for _, lot in (Plot:FindFirstChild('Lots') :: Folder):GetChildren() do
		street.Lots[lot.Name] = serializeLot(lot)
	end

	return street
end

local function tag(Item: Instance, Player: Player, Category: string, Id: string, Cost: number)
	Item:SetAttribute('Owner', Player.UserId)
	Item:SetAttribute('Category', Category)
	Item:SetAttribute('Id', Id)
	Item:SetAttribute('Cost', Cost)
end

local function restoreItem(Player: Player, Lot: Instance, Row: {any})
	local story = BLD_UTILS.GetStoryLot(Lot, Row[1])

	if not story then
		return
	end

	local code = Row[2]

	if code == 'F' or code == 'R' then
		local category = if code == 'F' then 'Floors' else 'Roofs'
		local config = BLD_CONFIGS[category][Row[4]]

		if config then
			local piece = BLD_UTILS.CreateCell(story, category, config, Row[3])
			tag(piece, Player, category, Row[4], Row[5])
			BLD_UTILS.SetLookData(piece, Row[6])
			piece.Parent = BLD_UTILS.GetFolder(story, category)
		end
	elseif code == 'W' then
		local config = BLD_CONFIGS.Walls[Row[4]]

		if config then
			local wall = BLD_UTILS.CreateWall(story, config, Row[3], if typeof(Row[7]) == 'number' and Row[7] > 0 and Row[7] <= 1 then Row[7] else nil)
			tag(wall, Player, 'Walls', Row[4], Row[5])
			BLD_UTILS.SetLookData(wall, Row[6])
			wall.Parent = BLD_UTILS.GetFolder(story, 'Walls')
		end
	elseif code == 'O' then
		local config = BLD_CONFIGS.Openings[Row[4]]
		local wallConfig = BLD_CONFIGS.Walls[Row[6]]

		if config and wallConfig then
			local opening = BLD_UTILS.CreateOpening(story, config, wallConfig, Row[3])
			tag(opening, Player, 'Openings', Row[4], Row[5])
			opening:SetAttribute('WallId', Row[6])
			BLD_UTILS.SetLookData(opening, Row[7])
			opening.Parent = BLD_UTILS.GetFolder(story, 'Walls')
		end
	elseif code == 'U' then
		local id, x, z, rotation = Row[3], Row[5], Row[6], Row[7]
		local config = FRN_CONFIGS.Items[id]
		local asset = FRN_UTILS.GetAsset(id)

		if config and asset then
			local sx, sz = FRN_UTILS.GetFootprint(id, rotation)
			local furniture = FRN_UTILS.CreateModel(id, story)

			furniture:PivotTo(FRN_UTILS.GetCFrame(story, id, x, z, rotation))
			tag(furniture, Player, 'Furniture', id, Row[4])
			furniture:SetAttribute('LocalX', x)
			furniture:SetAttribute('LocalZ', z)
			furniture:SetAttribute('SizeX', sx)
			furniture:SetAttribute('SizeZ', sz)

			if config.Hole then
				furniture:SetAttribute('Hole', true)
			end

			BLD_UTILS.SetLookData(furniture, Row[8])
			furniture.Parent = BLD_UTILS.GetFolder(story, 'Furniture')
			FRN_Server:Setup(story, furniture)
		end
	end
end

local function restoreLot(Player: Player, Lot: Instance, Entry: {[string]: any})
	local order = {F = 1, W = 2, O = 3, R = 4, U = 5}
	local items = Entry.Items or {}

	if typeof(Entry.Ceilings) == 'table' then
		for index, height in Entry.Ceilings do
			local story = BLD_UTILS.GetStoryLot(Lot, tonumber(index) or 0)

			if story and table.find(BLD_CONFIGS.Ceilings, height) then
				story:SetAttribute('Ceiling', if height == BLD_CONFIGS.WallHeight then nil else height)
			end
		end

		BLD_UTILS.Restack(Lot)
	end

	table.sort(items, function(A, B)
		if A[1] ~= B[1] then
			return A[1] < B[1]
		end

		return (order[A[2]] or 9) < (order[B[2]] or 9)
	end)

	for _, row in items do
		local ok, err = pcall(restoreItem, Player, Lot, row)

		if not ok then
			warn('Save restore skipped an item on', Lot.Name, err)
		end
	end

	local job = Entry.Job or {}

	if typeof(job.JobType) == 'string' and JOB_CONFIGS.Types[job.JobType] then
		for key, value in job do
			Lot:SetAttribute(key, value)
		end

		Lot:SetAttribute('Offers', nil)
		Lot:SetAttribute('JobStart', WKS:GetServerTimeNow())

		if job.State == 'Rented' then
			HSE_SSignals.RentStarted:Fire(Lot :: Model, JOB_CONFIGS.Types[job.JobType].Residents)
		end
	end

	HSE_Server:Queue(Lot)
end

local function restoreStreet(Player: Player, Plot: Model)
	local street = DAT_Server:get(Player, 'Street')

	if typeof(street) ~= 'table' or typeof(street.Lots) ~= 'table' then
		return
	end

	restoring[Player] = true

	Plot:SetAttribute('RoadLevel', math.clamp(tonumber(street.Road) or 1, 1, #PLT_CONFIGS.Roads))

	for name, entry in street.Lots do
		local lot = (Plot:FindFirstChild('Lots') :: Folder):FindFirstChild(name)

		if lot and typeof(entry) == 'table' then
			lot:SetAttribute('Level', math.clamp(tonumber(entry.Level) or 1, 1, #PLT_CONFIGS.Lots))
		end
	end

	PLT_Server:Refresh(Plot)

	for name, entry in street.Lots do
		local lot = (Plot:FindFirstChild('Lots') :: Folder):FindFirstChild(name)

		if lot and typeof(entry) == 'table' then
			local ok, err = pcall(restoreLot, Player, lot, entry)

			if not ok then
				warn('Save restore failed for', name, err)
			end
		end
	end

	restoring[Player] = nil
	cache[Player] = street

	RPS.Remotes.InterfaceService.Notify:FireClient(Player, 'WELCOME BACK! YOUR STREET IS JUST HOW YOU LEFT IT!', Color3.fromRGB(90, 255, 120))
	task.delay(3, payAway, Player, street.SavedAt)
end

local function snapshot(Player: Player, Plot: Model?)
	local plot = Plot or PLT_Server:GetPlot(Player)

	if not plot or restoring[Player] then
		return
	end

	local ok, street = pcall(serializePlot, plot)

	if ok then
		cache[Player] = street

		if ready(Player) then
			DAT_Server:set(Player, 'Street', street, true)
		end
	else
		warn('Save snapshot failed for', Player.Name, street)
	end
end

local function saveCareer(Player: Player, Name: string)
	if not ready(Player) then
		return
	end

	if string.sub(Name, 1, 3) == 'Pro' then
		local value = Player:GetAttribute(Name)

		if typeof(value) == 'number' then
			DAT_Server:set(Player, {'Career', string.sub(Name, 4)}, value, true)
		end
	elseif string.sub(Name, 1, 5) == 'Prize' and Player:GetAttribute(Name) == true then
		DAT_Server:set(Player, {'Prizes', string.sub(Name, 6)}, true, true)
	end
end

local function loadPlayer(Player: Player)
	DAT_Server:waitForData(Player)

	if Player.Parent ~= PLS then
		return
	end

	for track, xp in DAT_Server:get(Player, 'Career') or {} do
		if typeof(xp) == 'number' then
			Player:SetAttribute('Pro'..track, xp)
		end
	end

	for prize, owned in DAT_Server:get(Player, 'Prizes') or {} do
		if owned == true then
			Player:SetAttribute('Prize'..prize, true)
		end
	end

	loaded[Player] = true

	Player.AttributeChanged:Connect(function(Name)
		saveCareer(Player, Name)
	end)

	local street = DAT_Server:get(Player, 'Street')
	local plot = PLT_Server:GetPlot(Player)

	if plot then
		restoreStreet(Player, plot)
	elseif typeof(street) == 'table' and typeof(street.Lots) == 'table' and next(street.Lots) then
		RPS.Remotes.InterfaceService.Notify:FireClient(Player, 'CLAIM A STREET AND YOUR HOUSES WILL MOVE IN!', Color3.fromRGB(255, 214, 64))
	end
end

function SaveServiceServer:Init()
	PLT_SSignals.Claimed:Connect(function(Player, Plot)
		if loaded[Player] then
			restoreStreet(Player, Plot)
		end
	end)

	PLT_SSignals.Released:Connect(function(Plot, Player)
		if Player then
			snapshot(Player, Plot)
		end
	end)

	DAT_Server:addPlayerRemovingCallback(function(Player, Data)
		local plot = PLT_Server:GetPlot(Player)

		if plot then
			local ok, street = pcall(serializePlot, plot)

			if ok then
				cache[Player] = street
			end
		end

		if cache[Player] then
			cache[Player].SavedAt = os.time()
			Data.Street = cache[Player]
		end

		cache[Player] = nil
		loaded[Player] = nil
		restoring[Player] = nil
		paidAway[Player] = nil
	end)

	PLS.PlayerAdded:Connect(loadPlayer)

	for _, player in PLS:GetPlayers() do
		task.spawn(loadPlayer, player)
	end

	task.spawn(function()
		local elapsed = 0

		while true do
			task.wait(SNAPSHOT_EVERY)
			elapsed += SNAPSHOT_EVERY

			for _, player in PLS:GetPlayers() do
				snapshot(player)

				if elapsed >= FORCE_SAVE_EVERY and ready(player) then
					local profile = DAT_Server:getProfile(player)

					pcall(function()
						profile:Save()
					end)
				end
			end

			if elapsed >= FORCE_SAVE_EVERY then
				elapsed = 0
			end
		end
	end)

	game:BindToClose(function()
		for _, player in PLS:GetPlayers() do
			snapshot(player)
		end
	end)
end

return SaveServiceServer
