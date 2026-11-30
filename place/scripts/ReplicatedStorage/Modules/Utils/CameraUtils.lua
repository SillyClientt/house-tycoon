--!strict
local CutsceneUtils = {}

local WKS = game:GetService('Workspace')
local TWS = game:GetService('TweenService')
local PLS = game:GetService('Players')

local plr = PLS.LocalPlayer :: Player
local char = plr.Character or plr.CharacterAdded:Wait()
local cam = WKS.CurrentCamera :: Camera

local tween: Tween?
local fovTween: Tween?

-- get camera
function CutsceneUtils.GetCamera(): Camera
	return cam
end

-- play a cutscene panning the camer from cframe1 to cframe2 over the given tween info
function CutsceneUtils.PlayCutscene(CFrame1: CFrame, CFrame2: CFrame, Info: TweenInfo, FieldOfView1: number?, FieldOfView2: number?): Tween
	if fovTween then
		fovTween:Destroy()
		fovTween = nil
	end
	
	if tween then
		tween:Destroy()
	end
	
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame1
	cam.FieldOfView = FieldOfView1 or cam.FieldOfView
	
	local props = {
		CFrame = CFrame2,
	}
	
	if FieldOfView2 then
		props.FieldOfView = FieldOfView2
	end
	
	tween = TWS:Create(cam, Info, props);
	(tween :: Tween):Play()
	
	return tween :: Tween
end

-- follow object
function CutsceneUtils.SubjectToObject(Object: BasePart, Type: Enum.CameraType, FieldOfView1: number, Info: TweenInfo?, FieldOfView2: number?)
	cam.CameraType = Type
	cam.CameraSubject = Object

	if fovTween then
		fovTween:Destroy()
		fovTween = nil
	end
	
	cam.FieldOfView = FieldOfView1
	
	if Info and FieldOfView2 then
		if FieldOfView2 then
			fovTween = TWS:Create(cam, Info, {FieldOfView = FieldOfView2});
			(fovTween :: Tween):Play()
		end
	end
end

-- reset camera to normal
function CutsceneUtils.ResetCamera(FOV: number?, Subject: Humanoid?)
	if tween then
		tween:Destroy()
		tween = nil
	end
	
	if fovTween then
		fovTween:Destroy()
		fovTween = nil
	end
	
	cam.CameraSubject = Subject or cam.CameraSubject
	cam.CameraType = Enum.CameraType.Custom
	cam.FieldOfView = FOV or 70
end

-- get if a cutscene is playing and return the tween if it is
function CutsceneUtils.GetPlayingCutscene(): (Tween?, Tween?)
	return tween, fovTween
end

-- set camera to a cframe
function CutsceneUtils.SetCameraToCFrame(CFrame: CFrame, FOV: number?)
	if fovTween then
		fovTween:Destroy()
		fovTween = nil
	end
	
	if tween then
		tween:Destroy()
		tween = nil
	end
	
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame
	cam.FieldOfView = FOV or cam.FieldOfView
end

-- tween the camera's field of view
function CutsceneUtils.TweenFOV(FOV: number, Info: TweenInfo): Tween
	if fovTween then
		fovTween:Destroy()
		fovTween = nil
	end
	
	fovTween = TWS:Create(cam, Info, {FieldOfView = FOV});
	(fovTween :: Tween):Play()
	
	return fovTween :: Tween
end

return CutsceneUtils
