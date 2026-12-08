--!strict
local AmbienceServiceClient = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SDS = game:GetService('SoundService')
local WKS = game:GetService('Workspace')

--// Modules
local SND_CONFIGS = require(RPS.Modules.Configs.SoundConfigs)
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)
local SET_Client = require(RPS.Modules.Services.SettingsService.SettingsServiceClient)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player

local function sound(Parent: Instance, Config: {[string]: any}, Looped: boolean, Group: string): Sound
	local new = Instance.new('Sound')
	new.SoundId = Config.Id
	new.Volume = Config.Volume
	new.Looped = Looped
	new.SoundGroup = SET_Client:GetGroup(Group)

	if Config.Range then
		new.RollOffMode = Enum.RollOffMode.InverseTapered
		new.RollOffMinDistance = 10
		new.RollOffMaxDistance = Config.Range
	end

	new.Parent = Parent

	return new
end

local function setupLakes()
	local scenery = WKS:WaitForChild('Map'):WaitForChild('Scenery', 30)
	local lakes = scenery and scenery:WaitForChild('Lakes', 30)

	if not lakes then
		return
	end

	for _, lake in lakes:GetChildren() do
		if lake:IsA('Model') then
			local cf = lake:GetBoundingBox()
			local anchor = Instance.new('Attachment')
			anchor.Name = 'LakeSound'
			anchor.Parent = WKS.Terrain
			anchor.WorldPosition = Vector3.new(cf.Position.X, 0.2, cf.Position.Z)

			sound(anchor, SND_CONFIGS.Water, true, 'Water'):Play()
		end
	end
end

local function play(Name: string)
	local folder = SDS:FindFirstChild('Interface')
	local found = folder and folder:FindFirstChild(Name)

	if found and found:IsA('Sound') then
		SDS:PlayLocalSound(found)
	end
end

function AmbienceServiceClient:Init()
	for _, config in SND_CONFIGS.Ambience do
		sound(SDS, config, true, 'Ambience'):Play()
	end

	sound(SDS, SND_CONFIGS.Wind, true, 'Ambience'):Play()

	local interface = SDS:FindFirstChild('Interface') or Instance.new('Folder')
	interface.Name = 'Interface'
	interface.Parent = SDS

	for name, config in SND_CONFIGS.Interface do
		if not interface:FindFirstChild(name) then
			local new = sound(interface, config, false, 'Interface')
			new.Name = name
		end
	end

	INT_CSignals.Celebrate:Connect(function()
		play('Reward')
	end)

	plr.AttributeChanged:Connect(function(Name)
		if string.sub(Name, 1, 4) == 'Pass' then
			play('Success')
		end
	end)

	task.spawn(setupLakes)

	INT_UTILS.SetSounds(play)
end

return AmbienceServiceClient
