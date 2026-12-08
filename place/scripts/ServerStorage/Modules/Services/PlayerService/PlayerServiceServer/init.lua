--!strict
local PlayerServiceServer = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local RNS = game:GetService('RunService')
local WKS = game:GetService('Workspace')

--// Modules
local DAT_Server = require(RPS.Modules.Packages.DataService).server
local DEFAULT_DATA = require(script.DefaultData)

local testing = RNS:IsStudio() and WKS:GetAttribute('Testing') == true

local FULL_SIZE = {
	HeightScale = 1,
	WidthScale = 1,
	DepthScale = 1,
	HeadScale = 1,
	BodyTypeScale = 0,
	ProportionScale = 0
}

local MIN_HEIGHT = 4.6
local BODY = {'Torso', 'LeftArm', 'RightArm', 'LeftLeg', 'RightLeg'}

local function bodyHeight(Character: Model): number
	local head = Character:FindFirstChild('Head') :: BasePart?
	local low = math.huge

	for _, name in {'LeftFoot', 'RightFoot'} do
		local foot = Character:FindFirstChild(name) :: BasePart?

		if foot then
			low = math.min(low, foot.Position.Y - foot.Size.Y / 2)
		end
	end

	if not head or low == math.huge then
		return MIN_HEIGHT
	end

	return head.Position.Y + head.Size.Y / 2 - low
end

local function fullSize(Character: Model)
	local humanoid = Character:WaitForChild('Humanoid', 10) :: Humanoid?

	if not humanoid or humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		return
	end

	local ok, description = pcall(humanoid.GetAppliedDescription, humanoid)

	if not ok or not description then
		return
	end

	local changed = false

	for key, value in FULL_SIZE do
		if (description :: any)[key] ~= value then
			(description :: any)[key] = value
			changed = true
		end
	end

	if changed then
		pcall(humanoid.ApplyDescription, humanoid, description)
		task.wait(0.2)
	end

	if Character.Parent and bodyHeight(Character) < MIN_HEIGHT then
		for _, key in BODY do
			(description :: any)[key] = 0
		end

		pcall(humanoid.ApplyDescription, humanoid, description)
	end
end

local function watchCharacter(Player: Player)
	Player.CharacterAppearanceLoaded:Connect(fullSize)

	if Player.Character and Player:HasAppearanceLoaded() then
		task.spawn(fullSize, Player.Character)
	end
end

function PlayerServiceServer:Init()
	DAT_Server:init({
		template = DEFAULT_DATA,
		profileStoreIndex = 'Public v0',
		resetData = if RNS:IsStudio() and WKS:GetAttribute('ResetData') == true then true else nil,
		useMock = if testing then true else nil,
	})

	local function load(Player: Player)
		DAT_Server:waitForData(Player)
	end

	PLS.PlayerAdded:Connect(function(Player)
		watchCharacter(Player)
		load(Player)
	end)

	for _, player in PLS:GetPlayers() do
		watchCharacter(player)
		task.spawn(load, player)
	end

	task.spawn(function()
		while true do
			local waited = task.wait(1)

			for _, player in PLS:GetPlayers() do
				if DAT_Server:hasProfile(player) then
					DAT_Server:update(player, 'TotalTimePlayed', function(Old: number?)
						return (Old or 0) + waited
					end)
				end
			end
		end
	end)
end

return PlayerServiceServer
