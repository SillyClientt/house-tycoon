# Design a House

Roblox house-design game: build a house with walls, floors, roofs and furniture, then sell or rent it.

## Layout
- `src/` is synced with Rojo (`rojo serve`): `ReplicatedStorage/Modules`, `ServerStorage/Modules`, and the two `Runtime` scripts.
- The UI is real UI in `StarterGui` (HUD and windows), built in Studio and sized with Scale, `UIAspectRatioConstraint` and anchor points. It is not in this repo, only the scripts that drive it.
- `setup/` has the numbered Studio command-bar scripts that built the world and the UI, in order. `26_ScaleUI.lua` converted the UI to Scale, `27_HudTidy.lua` and `29_TopPills.lua` laid out the HUD, `28_Plaza.lua` built the spawn plaza.
- `archive/` holds code that is no longer used.

## Rules for the code
`--!strict`, single quotes, tabs, service aliases, a `:Init()` on each Service module, no comments.

## Studio testing
- Workspace attribute `ResetData = true` wipes saved data on join. Set it to false to test saving.
- Max players per server is 4 (Creator Hub > Game Settings).

## Monetization
Game passes and developer products are listed in `StoreConfigs`. Ids of 0 show "not set up yet". Every purchase gives a fixed result, with no luck or crates.
