--!strict
local FurnitureServiceServer = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')
local HTP = game:GetService('HttpService')

local FUR_UTILS = require(RPS.Modules.Utils.FurnitureUtils)
local DAT_Server = require(RPS.Modules.Packages.DataService).server

local templates = RPS:WaitForChild('Furniture')
local remotes = RPS.Remotes.FurnitureService

local playerFolders: {[Player]: Folder} = {}
local ready: {[Player]: boolean} = {}
local lastRequest: {[Player]: number} = {}

-- check request
local function checkRequest(Player: Player): boolean
	if not ready[Player] then
		return false
	end

	local now = os.clock()

	if now - (lastRequest[Player] or 0) < 0.2 then
		return false
	end

	lastRequest[Player] = now
	return true
end

-- load furniture
function FurnitureServiceServer:LoadPlayer(Player: Player)
	if playerFolders[Player] then
		return
	end

	local folder = Instance.new('Folder')
	folder.Name = `Furniture_{Player.UserId}`
	folder.Parent = WKS

	playerFolders[Player] = folder

	local data = DAT_Server:waitForData(Player)

	if not data or Player.Parent ~= PLS then
		return
	end

	local furniture = data:get('Furniture') or {}

	for id, item in furniture do
		local template = templates:FindFirstChild(item.Name)

		if not template or not template:IsA('Model') then
			continue
		end

		local model = template:Clone()
		model.Name = id

		FUR_UTILS.PlaceFurniture(
			model,
			Vector3.new(item.X, item.Y, item.Z),
			item.Rotation
		)

		model.Parent = folder
	end

	ready[Player] = true
end

-- place furniture
function FurnitureServiceServer:PlaceFurniture(
	Player: Player,
	Name: any,
	Position: any
)
	if not checkRequest(Player) then
		return
	end

	if typeof(Name) ~= 'string' or typeof(Position) ~= 'Vector3' then
		return
	end

	-- check position numbers
	for _, number in {Position.X, Position.Y, Position.Z} do
		if number ~= number or math.abs(number) > 1000000 then
			return
		end
	end

	local folder = playerFolders[Player]
	local template = templates:FindFirstChild(Name)

	if not folder or not template or not template:IsA('Model') then
		return
	end

	if #folder:GetChildren() >= 100 then
		return
	end

	local model = template:Clone()
	local id = HTP:GenerateGUID(false)

	model.Name = id
	FUR_UTILS.PlaceFurniture(model, Position, 0)

	DAT_Server:update(Player, 'Furniture', function(Old)
		local furniture = table.clone(Old or {})

		furniture[id] = {
			Name = Name,
			X = Position.X,
			Y = Position.Y,
			Z = Position.Z,
			Rotation = 0,
		}

		return furniture
	end)

	model.Parent = folder
end

-- rotate furniture
function FurnitureServiceServer:RotateFurniture(Player: Player, Id: any)
	if not checkRequest(Player) or typeof(Id) ~= 'string' then
		return
	end

	local folder = playerFolders[Player]
	local model = folder and folder:FindFirstChild(Id)

	if not model or not model:IsA('Model') then
		return
	end

	local furniture = DAT_Server:get(Player, 'Furniture')
	local item = furniture and furniture[Id]

	if not item then
		return
	end

	local rotation = (item.Rotation + 90) % 360

	DAT_Server:update(Player, 'Furniture', function(Old)
		local updated = table.clone(Old)
		local newItem = table.clone(updated[Id])

		newItem.Rotation = rotation
		updated[Id] = newItem

		return updated
	end)

	FUR_UTILS.PlaceFurniture(
		model,
		Vector3.new(item.X, item.Y, item.Z),
		rotation
	)
end

-- initialize furniture service server-side
function FurnitureServiceServer:Init()
	remotes.PlaceFurniture.OnServerEvent:Connect(function(Player, Name, Position)
		FurnitureServiceServer:PlaceFurniture(Player, Name, Position)
	end)

	remotes.RotateFurniture.OnServerEvent:Connect(function(Player, Id)
		FurnitureServiceServer:RotateFurniture(Player, Id)
	end)

	PLS.PlayerAdded:Connect(function(Player)
		FurnitureServiceServer:LoadPlayer(Player)
	end)

	PLS.PlayerRemoving:Connect(function(Player)
		local folder = playerFolders[Player]

		if folder then
			folder:Destroy()
		end

		playerFolders[Player] = nil
		ready[Player] = nil
		lastRequest[Player] = nil
	end)

	for _, player in PLS:GetPlayers() do
		task.spawn(function()
			FurnitureServiceServer:LoadPlayer(player)
		end)
	end
end

return FurnitureServiceServer