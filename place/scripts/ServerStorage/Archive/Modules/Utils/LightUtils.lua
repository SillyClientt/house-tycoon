--!strict
local LightUtils = {}

local LTG = game:GetService('Lighting')
local TWS = game:GetService("TweenService")

local tween: Tween
local initCF: {[Instance]: CFrame} = {}

-- tween lighting
function LightUtils.TweenLighting(Props: {[string]: any}, Info: TweenInfo): Tween
	if tween then
		tween:Destroy()
	end
	
	tween = TWS:Create(LTG, Info, Props)
	tween:Play()
	
	return tween
end

return LightUtils
