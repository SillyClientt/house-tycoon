--!strict
local SettingsServiceClient = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local SDS = game:GetService('SoundService')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local Signal = require(RPS.Modules.Packages.Signal)
local SET_CONFIGS = require(RPS.Modules.Configs.SettingsConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player

SettingsServiceClient.Changed = Signal() :: Signal.Signal<string, any>

local values: {[string]: any} = {Master = SET_CONFIGS.Master}
local groups: {[string]: SoundGroup} = {}
local saveAt = 0
local window: Frame

for _, config in SET_CONFIGS.Groups do
	values[config.Id] = config.Default
end

for _, config in SET_CONFIGS.Toggles do
	values[config.Id] = config.Default
end

local function applyVolumes()
	for id, group in groups do
		group.Volume = (values.Master or 1) * (values[id] or 1)
	end
end

local function assign(Sound: Instance)
	if not Sound:IsA('Sound') then
		return
	end

	local current = Sound.SoundGroup

	if current then
		local id = SET_CONFIGS.Folders[current.Name]

		if id and groups[id] then
			Sound.SoundGroup = groups[id]
		end

		return
	end

	local parent: Instance? = Sound.Parent

	while parent and parent ~= SDS do
		local id = SET_CONFIGS.Folders[parent.Name]

		if id and groups[id] then
			Sound.SoundGroup = groups[id]
			return
		end

		parent = parent.Parent
	end

	if Sound:IsDescendantOf(SDS) then
		Sound.SoundGroup = groups.Interface
	end
end

local function queueSave()
	local at = os.clock() + SET_CONFIGS.SaveDelay
	saveAt = at

	task.delay(SET_CONFIGS.SaveDelay, function()
		if saveAt == at then
			RPS.Remotes.SettingsService.Save:FireServer(values)
		end
	end)
end

local function set(Key: string, Value: any)
	if values[Key] == Value then
		return
	end

	values[Key] = Value
	applyVolumes()
	queueSave()
	SettingsServiceClient.Changed:Fire(Key, Value)
end

local function load()
	local saved

	for _ = 1, 40 do
		local ok, data = pcall(function()
			return DAT_Client:get('Settings')
		end)

		if ok and typeof(data) == 'table' then
			saved = data
			break
		end

		task.wait(0.25)
	end

	if not saved then
		return
	end

	for key, value in saved do
		if values[key] ~= nil and typeof(value) == typeof(values[key]) then
			values[key] = value
			SettingsServiceClient.Changed:Fire(key, value)
		end
	end

	applyVolumes()
end

-- play a short bit of the sound at the new volume, so the slider can be heard working
local PREVIEW_LENGTH = 2
local previewing: {[string]: Sound} = {}

local function preview(Config: {[string]: any})
	local group = groups[Config.Id]

	if not Config.Preview or not group or previewing[Config.Id] then
		return
	end

	local sound = Instance.new('Sound')
	sound.SoundId = Config.Preview
	sound.SoundGroup = group
	sound.Parent = SDS
	sound:Play()
	previewing[Config.Id] = sound

	task.delay(PREVIEW_LENGTH, function()
		previewing[Config.Id] = nil
		sound:Destroy()
	end)
end

local function hook()
	local gui = plr:WaitForChild('PlayerGui'):WaitForChild('Settings')
	local button = INT_UTILS.GetSideButton('Settings')

	window = gui:WaitForChild('Window') :: Frame

	local list = INT_UTILS.HookWindow(window):WaitForChild('List')

	INT_UTILS.HookSlider(list:WaitForChild('Master') :: Frame, values.Master, function(Value)
		set('Master', Value)
	end)

	for _, config in SET_CONFIGS.Groups do
		INT_UTILS.HookSlider(list:WaitForChild(config.Id) :: Frame, values[config.Id], function(Value)
			set(config.Id, Value)
			preview(config)
		end)
	end

	for _, config in SET_CONFIGS.Toggles do
		INT_UTILS.HookToggle(list:WaitForChild(config.Id) :: Frame, values[config.Id], function(Value)
			set(config.Id, Value)
		end)
	end

	button.Activated:Connect(function()
		if window.Visible then
			window.Visible = false
		else
			INT_UTILS.Open(window)
		end
	end)
end

function SettingsServiceClient:Get(Key: string): any
	return values[Key]
end

function SettingsServiceClient:GetGroup(Id: string): SoundGroup?
	return groups[Id]
end

function SettingsServiceClient:Init()
	for _, config in SET_CONFIGS.Groups do
		local group = SDS:WaitForChild(config.Id) :: SoundGroup

		groups[config.Id] = group
	end

	applyVolumes()

	for _, sound in SDS:GetDescendants() do
		assign(sound)
	end

	SDS.DescendantAdded:Connect(function(Sound)
		task.defer(assign, Sound)
	end)

	task.spawn(function()
		load()
		hook()
	end)
end

return SettingsServiceClient
