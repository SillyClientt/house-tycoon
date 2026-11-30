--!strict
local AudioUtils = {}

local SDS = game:GetService('SoundService')
local TWS = game:GetService('TweenService')

local music: Sound
local tweens: {[Sound]: Tween} = {}

-- play music change if another is active
function AudioUtils.PlayMusic(Sound: Sound, Info: TweenInfo?, Props: {[string]: any}?, InitialProps: {[string]: any}?)
	if music and music.IsPlaying then
		music:Stop()
	end
	
	music = Sound
	music:Play()
	
	if InitialProps then
		for property, value in InitialProps do
			music[property] = value
		end
	end
	
	if Info and Props then
		AudioUtils.TweenMusic(Info, Props)
	end
end

-- tween sound
function AudioUtils.TweenMusic(Info: TweenInfo, Props: {[string]: any}, InitialProps: {[string]: any}?): Tween
	if InitialProps then
		for property, value in InitialProps do
			music[property] = value
		end
	end

	local tween = TWS:Create(music, Info, Props)
	tween:Play()
	
	tweens[music] = tween
	
	return tweens[music]
end

-- return playing music
function AudioUtils.GetMusic(): Sound
	return music
end

-- get mumble for gender
function AudioUtils.AddMumble(Character: Model, Gender: string): Sound
	local sounds = (SDS.Mumbles:FindFirstChild(Gender) :: Folder):GetChildren()
	local sound = sounds[math.random(1, #sounds)]:Clone() :: Sound
	
	sound.Parent = Character:FindFirstChild('Head') :: BasePart
	
	return sound
end

-- reset music
function AudioUtils.ResetMusic()
	AudioUtils.PlayMusic(SDS.Ambience.Ambient)
end

return AudioUtils
