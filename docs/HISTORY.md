# History of the game

What L asked for, in order, and what was built. Commit ids are in brackets. Bugs and their fixes are in `docs/BUGS.md`.

## 25 Nov 2026: House Tycoon, first version [905fee3]
- L wanted a design-your-own-house tycoon, Retail Tycoon style: build, furnish, sell or rent; unlock more land with cash and Robux; several floors; lots of furniture that adds value; houses must be clean and well lit.
- Built on its own: Room tool and walls (6-stud tiles, 14-stud walls, top-down build camera), NPC buyers and tenants visible inside houses, dirt over time, per-tile light, a sunny suburb map with streets, park, town square and day/night. The full place file and a binary-to-XML converter were in that commit (removed later).
- UI direction changed to a cozy home-sim look (cream rounded cards, real icons), later replaced by the team's candy style.

## 26 to 27 Nov: moved onto the team's base place
- L shared the team's simpler base place ("Design a House"). Work continued in levels on top of it, copying the previous coder's style exactly (no comments, not too advanced).
- Level 1: show the price while dragging a wall, Remove tool that refunds the full price. Saving left until the end.

## 29 Nov: Design a House rebuild [ea9bb98, b671ead]
- Levels on the team base: build bar, catalogue, jobs board, professions, daily, free gifts, store.
- All UI converted to real StarterGui UI using Scale, UIAspectRatioConstraint and AnchorPoints (like L's Warboard game). Right side only Career / Store / Daily / Streets / Settings; event and free gift at top centre; floor, view and light-map tools only inside build mode.
- Free Gift: 6 playtime rewards a day, a different set each day. Random events with a closable bubble. New spawn plaza with fountain, animals, quieter ambience. Max 4 players.
- Repo made rebuildable: base modules, all remotes, project mapping, docs.

## 29 Nov: heights and stairs [49dea7d, ff752ab]
- Leaves and wind start at 5% volume.
- Four missing stair models rebuilt; stairs stretch to the ceiling.
- Per-wall height (Rise) and per-floor ceiling height.

## 29 Nov: second batch [63f945e to 31b5b93]
- Streets reset on rejoin: claim a street, then your houses load.
- UI fits every screen: TopPills with TopbarSafeInsets, manual CanvasSize for scrolling lists.
- Roof smash fixed (trims map to the roof cell).
- "COLOUR IT!" button in the shop opens the Colour tool.
- Analytics: onboarding funnel, House / Store / Playtime funnels, custom events, session counters, batched economy events.
- Group bonus: +10% Dirhams for SJoe Productions members, JOIN GROUP pill with the Roblox join prompt.
- Leaderboards next to spawn with ALL TIME / WEEKLY / TODAY tabs.
- Tutorial: 9 steps, locked UI unlocking step by step, 1,000 DH reward, SKIP from step 3, button tour at the end.

## 29 Nov: spoon-fed tutorial and furniture colours [9f0eb8b to 5aaec2c]
- L: "kids don't read text, spoon feed them". Tutorial rewritten around a big hand, glows and ghost lines, two or three words per step. About 30 small fixes from real play tests (see BUGS.md, Tutorial).
- Colour picker for every piece of furniture while placing (palette, any colour, reset); the colour is saved on the item.

## 30 Nov: pills [10450a7, dcb5b1c]
- FREE GIFT and JOIN GROUP no longer fill Studio's edit view, and show in game from the moment a player joins.

## 30 Nov: smash, stairs, characters, phone UI [d712941 to 4c53be6]
- Smash anything you can see, on any floor, from the outside view.
- Stairs no longer throw the camera around.
- Every player and resident is full size.
- Phone fixes: shop tabs, chips under the money, finger-sized colour panel, nothing off the left edge. Audited on desktop sizes, iPhone, iPad and PS5 in the emulator.

## 30 Nov: everything in the repo
- Docs for the next chat (WORKFLOW, HISTORY, BUGS), Studio tools, and the full place file with an instance index and every script's source in `place/`. The place had a fuller `EffectsUtils` and a tidier `FurnitureConfigs` than the repo; the repo now matches the place.

## Not done yet
- Real phone, tablet and console hardware tests.
- Creator Hub game pass and product ids in `StoreConfigs`.
