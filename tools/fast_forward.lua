-- Studio command-bar snippets used while play testing (run in the Client context, Workspace.Testing = true).
-- Each line is pasted on its own.

-- 1. Stand on street 1's claim pad, then hold E in the game view (on a phone emulator press and hold the CLAIM prompt for 4 s)
local pad=workspace.Plots.Plot1.ClaimPad game.Players.LocalPlayer.Character:PivotTo(pad.CFrame+Vector3.new(0,4,0))

-- 2. Take the FREE BUILD job on the left lot and skip the tutorial (skip works from step 3)
game.ReplicatedStorage.Remotes.HouseService.Accept:FireServer('Lot1L',0) task.wait(2) game.ReplicatedStorage.Remotes.TutorialService.Skip:FireServer()

-- 3. Test money (staff only, +10,000 each)
for i=1,5 do game.ReplicatedStorage.Remotes.StaffService.GiveMoney:FireServer() task.wait(0.3) end

-- 4. Turn the mock data store on or off (Edit context, before pressing Play)
workspace:SetAttribute('Testing', true)
