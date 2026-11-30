--!strict
local MusicServiceClient = {}

local RPS = game:GetService('ReplicatedStorage')
local CLS = game:GetService('CollectionService')
local SDS = game:GetService('SoundService')
local PLS = game:GetService('Players')

local plr = PLS.LocalPlayer :: Player

local AUD_UTILS = require(RPS.Modules.Utils.AudioUtils)

local playing: BasePart
local lastTouch: {[Model]: number} = {}

-- initialize cutscene service client-side
function MusicServiceClient:Init()
	for _, sensor in CLS:GetTagged('MusicSensor') :: {BasePart} do
		sensor.Touched:Connect(function(Touch)
			MusicServiceClient:LogTouch(sensor, Touch)
		end)
	end
	
	CLS:GetInstanceAddedSignal('MusicSensor'):Connect(function(Sensor: BasePart)
		Sensor.Touched:Connect(function(Touch)
			MusicServiceClient:LogTouch(Sensor, Touch)
		end)
	end)
end

-- log touch for gate
function MusicServiceClient:LogTouch(Sensor: BasePart, Touch: BasePart)
	local gate = Sensor.Parent :: Model
	local model = Touch:FindFirstAncestorOfClass('Model')
	if not model then
		return
	end

	local human = model:FindFirstChildOfClass('Humanoid')
	if not human then
		return
	end
	
	if plr.Character ~= model then
		return
	end
	
	if playing == Sensor then
		return
	end
	
	local playingMusic = AUD_UTILS.GetMusic()

	if playingMusic and playingMusic.Parent ~= SDS.Ambience then
		return
	end

	local musicName = Sensor:GetAttribute('Music')
	local music = SDS.Ambience:FindFirstChild(musicName) :: Sound?

	if playingMusic == music then
		return
	end
	
	if not music then
		return
	end
	
	playing = Sensor
	AUD_UTILS.PlayMusic(music)
end

return MusicServiceClient
