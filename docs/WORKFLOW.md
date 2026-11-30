# How to work on this game

Read this before changing anything. It is what the earlier chats learned the hard way.

## Who and what
- Owner: L (Roblox name KnifeAbilityTestKat). The place "Design a House" belongs to the group SJoe Productions (id 348279) and is edited in Team Create.
- Repo: `SillyClientt/house-tycoon`. `main` is the truth. Work on a branch (`wip3`, `wip4` were used), merge into `main` with `--no-ff` when tested. GitHub refuses branch deletes (403), so old branches stay.
- The live game only changes when L presses File > Publish to Roblox in Studio. Never publish for him.

## Standing rules from L
- Code: `--!strict`, single quotes, tabs, service aliases (`RPS`, `PLS`, `WKS`...), every Service has `:Init()`, no comments, must not look AI made, easy for another dev to edit. Follow the structure already there.
- Halal only: no gambling, no paid luck, no music.
- Deliver only the files that changed, and say where they go.
- Big design choices: ask one at a time. Bugs and small additions: just fix them.
- Kids play this. Keep on-screen text to two or three words and show, do not tell.
- Be honest about what was and was not tested. Say "not tested on real phones" when that is true.
- Studio dialogs: click Continue, never Always Continue. Never type passwords. Never run downloaded programs.
- Non-destructive: move old things to `ServerStorage.Archive` instead of deleting.

## Getting code into Studio (no Rojo running)
1. Commit and push the branch.
2. Run `tools/make_deploy.sh <base-commit>`. It prints one line of Luau.
3. Paste it into Studio's command bar (Edit mode, not while playing) and press Run. Click Continue on "Dangerous Command Detected" (HttpService).
4. The Output must say `DEPLOY n n`. The script turns HttpEnabled on, downloads each changed file from raw.githubusercontent.com at that exact commit, writes it with `ScriptEditorService:UpdateSourceAsync`, then puts HttpEnabled back.
5. To prove the place matches the repo: `tools/make_verify.sh <base-commit>`, run it the same way, expect `VERIFY n n BAD` with nothing after BAD.
6. Setup scripts (`setup/NN_*.lua`) that build UI or models are run the same way, or pasted whole into the command bar.

## Play testing in Studio
- Workspace attribute `Testing = true` uses a mock data store (fresh 500 DH player, tutorial from step 1). Set it in Edit mode before Play. Set it back to `false` when done so Studio tests use real saving again. `ResetData = true` wipes saved data on join.
- With `Testing = false` Studio loads L's real data (Dirhams, houses). Do not smash or sell his real houses while testing.
- Fast-forward snippets are in `tools/fast_forward.lua`: stand on the claim pad, take the FREE BUILD job, skip the tutorial, add test money.
- The command bar runs in the context chosen by the Client/Server tabs above the viewport while playing. Modules required from the command bar are fresh copies, so they do not share state with the running game; read instances and fire remotes instead.
- `tools/debug_label.lua` puts a text label on screen; then `_G.dbg('text')` shows values without reading the narrow Output panel.
- `tools/ui_audit.lua` (run while playing) opens every window, the catalogue, jobs, build bar, colour panel and controls one by one and lists any GuiObject outside the screen (`OUT`) or text that does not fit (`FIT`). Run it on every device size. Clean output is `BASE:` with nothing after it.
- Device emulator: the icons left of the device dropdown switch Mobile / Desktop / Console. Used: Current device, HD 1080, VGA 640x480, MacBook Preview 720x450, iPhone 17 Pro, iPad 10th generation, PS5. On the phone emulator, ProximityPrompts need a press-and-hold of about 4 s on the prompt; keyboard E does not work there.
- Camera keys in Play: arrow keys rotate. In build mode X / Z (PageUp / PageDown) change floor, Q stops, number keys pick tools.

## Things on L's PC that get in the way
- Discord notifications steal focus. Clicks then go nowhere, and clicks in the right part of the screen can be swallowed by an invisible overlay. If a click on the right side does nothing, it is probably this, not the game. Check with a `UserInputService.InputBegan` print before "fixing" a working button.
- Opening "Roblox Studio" again starts a second Studio with the start page. Switch back to the Design a House window from the taskbar instead.
- The command bar Run button sometimes needs a second click (the screen flashes and nothing runs).
- The Output panel splitter can be dragged to make it wide enough to read long prints.

## Where things live
- Code: `src/` (Rojo layout, see `docs/ARCHITECTURE.md`).
- UI: real ScreenGuis in StarterGui (HUD, windows, TopPills, Tutorial, HouseTools). Built by `setup/` scripts, then scaled by `26_ScaleUI.lua`. Sizes use Scale, `UIAspectRatioConstraint` and AnchorPoints, plus runtime fitting in `Interface/Devices.lua`, `Interface/Canvas.lua` and `Interface/PlaceColour.lua`.
- Models: furniture in `ReplicatedStorage.Assets.Furniture`, built by the furniture setup scripts. Stairs stretch to the ceiling at runtime (`FurnitureUtils.Stretch`).
- World: built by `setup/1`, `10`, `15`, `21`, `23`, `28`, `32`.
- The whole place: `place/DesignAHouse.rbxl`, indexed in `place/TREE.md` with every script in `place/scripts/`. When L sends a newer place file, replace it and rerun `tools/rbxl_tree.py`.
