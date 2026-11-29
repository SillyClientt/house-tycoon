# Architecture

## Project mapping (`default.project.json`)
- `ReplicatedStorage/Modules` from `src/ReplicatedStorage/Modules` (Configs, Utils, Services client modules, Packages)
- `ReplicatedStorage/Remotes` from `src/ReplicatedStorage/Remotes` (RemoteEvents as `.model.json`)
- `ServerStorage/Modules` from `src/ServerStorage/Modules` (server services)
- `ServerScriptService/Runtime` from `Runtime.server.lua`
- `StarterPlayerScripts/Runtime` from `Runtime.client.lua`

## Pattern
Each system is a Service module with `:Init()`. `Runtime.server.lua` requires and inits, in order: EconomyService, PlayerService, PlotService, BuildService, FurnitureService, HouseService, ProfessionService, EventService, SaveService, ResidentService, DoorService, StaffService, GiftService, StoreService, DailyService, SocialService, SettingsService. The client Runtime does the same for the client modules.

Server is the authority. Every remote validates its arguments and is rate limited. Configs are plain tables in `Modules/Configs`, shared by both sides.

## Economy
Server code never edits money directly. It fires:
`ECN_SSignals.Reward:Fire(Player, {Dirhams = n, Reputation = nil, Prestige = nil, Transaction = Enum.AnalyticsEconomyTransactionType.X}, Tag)` or `Deduct`.
`EconomyServiceServer` updates `Dirhams` in the profile and fires `Remotes.EconomyService.Rewarded / Deducted` to the client with (Currency, Amount, New, Tag). `Interface/Money.lua` animates the counter. `HouseServiceServer` keeps leaderstats synced.

## Data
`Packages/DataService` wraps ProfileStore and a Networker. `PlayerServiceServer` calls `DAT_Server:init` once with `PlayerServiceServer/DefaultData.lua` as the template and the profile store name `Housing v2`, then `waitForData` for every player. Workspace attributes in Studio: `ResetData = true` wipes data on join, `Testing = true` uses a mock store.

Data keys: Dirhams (500), Furniture, LastLogin, TotalTimePlayed, Houses, Career, Prizes, Street, Passes, Receipts, Store, Daily, Gifts, Quests, Liked, Likes, Earned, Settings.

## Remotes (all RemoteEvent)
- BuildService: AddOpening, Bulldoze, Ceiling, FillRoof, FillRoom, Paint, PlaceFloors, PlaceRoofs, PlaceWalls, RoofShape, Tint
- DailyService: ClaimQuest, ClaimStreak
- EconomyService: Deducted, Rewarded
- FurnitureService: Place
- GiftService: Claim
- HouseService: Accept, Cancel, Reject, Rent, Sell
- InterfaceService: Celebrate, Notify
- PlotService: UpgradeLot
- SettingsService: Save
- SocialService: Visit
- StaffService: GiveMoney

## Client modules
`Modules/Services/Interface/*` drive the HUD and windows (Money, Menu, Catalogue, Jobs, Profile, Gift, Controls, Notifications, Banner, Celebrate, Guide, BuildBar, BoardExit, Devices, Staff). Other client services: AmbienceService, AnimalService, BoardService, BuildService, CameraService, DailyService, EventService, FurnitureService, PlotService, ProfessionService, PromptsService, SettingsService, SocialService, StoreService, ViewService.

## Utils
BonusUtils, BuildUtils, EffectsUtils (`PlaySound(Sound, Position)`), FurnitureUtils, GridUtils, InputUtils, InterfaceUtils, JobUtils, PortraitUtils, ProfessionUtils, RoomUtils.

## Instance attributes used as shared state
Houses and items carry attributes such as Owner, State, Cost, Level, Complete, Shape, Tint, RoadLevel, JobType, JobStyle, JobClient, Rent, Stars. Players carry Pro, Staff, Offers, BoostUntil, DailyClaimed, ChallengeCount. Workspace carries EventTheme and EventEnds while an event runs. Story lots carry `Ceiling` (missing means 10) and walls carry `Rise` (missing means full); `BuildUtils.Restack` moves upper stories when a ceiling changes. Saves store `Ceilings` per lot and the rise as the 7th value of each wall row.
