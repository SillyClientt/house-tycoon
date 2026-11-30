# Rebuild guide

## What the repo contains
All Luau code, all configs, all 25 RemoteEvents, the DataService and Signal packages, and every Studio script that generated the world, furniture and UI.

## The place file
`place/DesignAHouse.rbxl` is the full place as of 30 Nov 2026 (world, furniture models, UI, sounds and code). The fastest rebuild is to open it in Studio and publish it. `place/TREE.md` indexes every instance and `place/scripts/` has every script's source. The `setup/` scripts are the record of how the world, furniture and UI were built on top of the team's base place.

## Verified and not verified
- Verified: every `require` path in `src/` resolves to a file; all `Remotes.X.Y` used in code have a RemoteEvent file; the live game ran in Studio with no client or server errors after the latest changes.
- Not verified: running `setup/0` to `29` from an empty place. Expect to fix gaps, especially missing base assets referenced by the scripts. Treat `setup/` as a record of what was built.

## Data store
Player data uses the ProfileStore index `Public v0`. Changing it starts everyone from zero.

## Steps
1. Create a new place. Install Rojo and run `rojo serve` in this folder, connect from Studio.
2. Confirm ReplicatedStorage has `Modules`, `Remotes`, and ServerStorage has `Modules`. Create `ReplicatedStorage/Assets` (Walls and other assets) and `SoundService`-referenced sounds used by `SoundConfigs`.
3. Run `setup/0_Cleanup.lua`, then the scripts in numeric order through `34_PlaceColour.lua` (script 19 does not exist), each pasted into the Studio command bar. Click Continue on the dangerous-command dialog.
4. Set Workspace attribute `ResetData` to true for first tests, false to test saving. Set `Testing` to true to use a mock data store.
5. Game Settings: max players 4.
6. In Creator Hub create the five passes and eight developer products from `StoreConfigs` at your prices, then put the ids in `StoreConfigs`.
7. Add your own user id to `StaffConfigs.UserIds` for the staff money tool.
8. Playtest: take a job, build, furnish, complete, sell, rent, daily, gift, events, visit and like.

## Not tested yet
Phone and controller testing, the full sell and rent loop under load, and the Creator Hub products.
