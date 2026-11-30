# Game design

## Idea
Players design a house, then cash in. A job board offers clients with a brief (house type, rooms, number of doors and windows, a style, wishes). The player builds on their lot, the house is inspected, and it is sold for Dirhams or kept and rented out. Money buys bigger lots, better roads and more furniture. No gambling, no crates, no music. Every purchase gives a fixed result.

## Core loop
1. Take a job from a job board (3 offers at a time, reroll with a short cooldown).
2. Build: walls, floors, roofs, doors and windows on a grid, up to 3 stories.
3. Furnish: place furniture from the catalogue, rooms are detected from their items.
4. Complete: the house is scored (tiles, rooms, items, style, bonuses, stars).
5. Sell for a value based on the score, or rent it out for Dirhams on an interval.
6. Spend on lots, roads, furniture and passes, repeat with harder jobs.

Currency: Dirhams (start with 500). Leaderstats show Dirhams and Houses.

## Plots, lots and roads
- Grid cell size 4 studs, up to 28 cells per side, up to 3 stories.
- Five roads, upgrade costs 0 / 1000 / 3000 / 7500 / 15000.
- Five lots, cells 12 / 16 / 20 / 24 / 28, costs 0 / 800 / 2500 / 6000 / 12000.
- Values live in `PlotConfigs`.

## Jobs and houses (`JobConfigs`)
House types in order: Hut, Tiny, Cottage, Family, Villa, Mansion, Palace, Renovation, Free (dream build). Each defines tiles, doors, windows, items, required rooms, stories, wishes, residents, bonus, required level and houses completed to unlock.
- Sell multiplier 1.5, rent share 0.06 of value every 30 seconds.
- Star system: 20 points per star, each star adds to the multiplier.
- Safe and stretch offers pay 0.7x and 1.6x of the base; style match pays 0.7 share.
- Sleeping items (Bed, BunkBed, Futon, Hammock) count for bedrooms.

## Professions (`ProfessionConfigs`)
Eight tracks, one per house family (Hut Maker, Cottage Crafter, Family Builder, Villa Designer, Mansion Master, Palace Architect, Fixer Upper, Dream Architect). Ten levels at 0, 2, 5, 9, 14, 20, 28, 38, 50, 65 completions. +5% sell value per level. Client tiers: Normal x1, Rich x1.2 (level 3), VIP x1.45 (level 6), Royal x1.75 (level 9).

## Building (`BuildConfigs`, `RoomConfigs`, `FurnitureConfigs`)
- Wall height 10, wall thickness 0.8, floor 0.4, roof 1, overhang 1.2.
- Many wall materials with per-cell costs (Brick 12, Wood 8, Plaster 10, Stone 16, plus colours, Shoji, Dark Timber, Iznik Tile, White Stone and more), tints, roof shapes, doors, windows.
- Eleven room kinds (Bedroom, Bathroom, Kitchen, Dining, Living, Office, Playroom, Laundry, Gym, Game Room, Garage) recognised from the furniture inside. Pets have their own items. Rooms can be bright or dim.
- Furniture has a cost, category, size and style tags. Royal pieces need the Royal pass; VIP pieces need VIP.
- Wall height: each wall can be FULL, 3/4, HALF or LOW (H key or the HEIGHT button while the wall tool is on). Doors and windows need a full wall.
- Ceiling height: each floor of each house can be 10, 12, 14 or 16 studs (C key or the CEILING button). Walls, doors, windows, roofs and stairs resize, and the floors above move up or down.
- Stairs stretch to the ceiling height of the floor they stand on. Placing stairs clears the floor and roof above them and refunds that money.

## Residents (`ResidentConfigs`)
When a house is sold or rented, residents (Roommate, Mom, Dad, Kid, Grandma by family size) walk the house and use furniture with an activity label and pose (sleep, sit, watch TV, cook). Every resident is full size, kids included.

## Characters
Every player is full size: on spawn the server sets height, width, depth and head scale to 1 and body type and proportion to 0, and if the avatar is still shorter than 4.6 studs (mini or short-leg bundles) it swaps the torso, arms and legs for the standard ones. Head, face, clothes and accessories stay.

## Smash
SMASH removes whatever the cursor is on, as long as the player can see it: it follows the line of sight through glass and hidden parts, on any floor of their own houses. In OUTSIDE view smash shows every floor, so pieces on higher floors (floating floors or roofs) can be seen and removed from floor 1.

## Stairs
Only the steps, wedges and ladder rungs of stairs and ladders collide. Rails, stringers and posts are see-through to collisions, so the camera no longer jumps in front of the player when stairs pass between them.

## Daily (`DailyConfigs`)
7 day streak, 500 up to 8000 plus a trophy on day 7. Three daily quests from eight types, a bonus of 3000 for finishing all three.

## Free gift (`GiftConfigs`)
Timed gifts at 5, 10, 20, 30, 45, 60 minutes, rotating over 7 day sets. Big Gifts pass makes it worth 3x.

## Events (`EventConfigs`)
One random event at a time, never the same twice in a row. First event after 60 to 240 s, gaps of 300 to 720 s. The event pill is hidden unless an event is running. The popup closes instantly with Close and auto-closes after 2 s if the player did not open it.
- Theme Rush: build in the announced style for x1.5
- Celebrity Client: x2 job on the board
- Speed Build: finish in 4 minutes for +50%
- Open House: visit and like houses, top three win 3000 / 1500 / 750 and trophies
- Rainy Day: strong roofs sell +30%
- Heatwave: many doors and windows sell +30%
Surprise requests (twins, pet, office, garden, bright home, plants) can appear during a build for x1.3.

## Store (`StoreConfigs`)
Passes: 2X Cash, VIP Builder (gold tag, VIP furniture, +10% sell), Royal Collection (10 royal pieces), Fast Rent (twice as often), Big Gifts (3x gift).
Products: Starter pack (10,000 + Builder Gnome, once), four Dirham packs (2,500 / 12,000 / 40,000 / 150,000), 2X Cash Boost (30 min), Rent Day Now (3 rent days), New Clients.
All ids are 0 until created in Creator Hub; the UI shows "not set up yet".

## Social (`SocialConfigs`)
Leaderboards stand around the spawn plaza: Top Builders (houses), Richest Builders (earned), Most Liked Streets (likes). Each board has ALL TIME, WEEKLY (resets Monday) and TODAY tabs, 10 entries, refreshed every 120 s. Visiting a street lets you like it: liker gets 150, owner 300.

Group: members of SJoe Productions (group 348279) earn +10% Dirhams from every sale and rent, on top of passes. A JOIN GROUP pill in the top bar opens the Roblox join prompt.

## Streets on rejoin
Players are not given a street when they join. They claim any free street and their saved houses load onto it.

## Tutorial (`TutorialConfigs`)
New players see only their profile and money. Kids do not read, so the guide shows, it does not tell: each step is one icon and two or three words (TAP BUILD!, DRAG LIKE THIS!, TAP THE BED!), a big hand points at or taps the exact thing, and buttons glow. For the room the hand draws each wall over yellow lines on the ground, farthest wall first. The card steps aside when it would cover what the hand points at, and the usual hint banner stays hidden until the guide ends. Steps: claim a street, pick the FREE BUILD client, build a closed room, floor, door, window, roof, buy and place a bed (the shop opens on it), tap STOP, sell. Buttons and build tools unlock as they are taught. Finishing gives 1,000 Dirhams and a short tour of the remaining buttons; windows stay shut until the tour ends. SKIP appears from step 3. Players with a house already built skip it automatically.

## Furniture colour
While placing any furniture a PICK A COLOUR panel sits above the floor bar: palette swatches, ANY COLOUR (hue strip and shade square) and RESET. The preview shows the colour and the item is placed with it (`Tint` attribute, saved with the house).

## Staff
`StaffConfigs.UserIds` lists staff who can give money to players (amount 10,000).

## Animals and ambience
Roaming animals in the world, ambience and wind at volume 0.05. No music.
