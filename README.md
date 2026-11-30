# Design a House

A Roblox game where you design a house on your own plot, furnish it, and sell it to a client or rent it out for steady income. Up to 4 players share a street, can visit each other's houses and like them.

Everything needed to understand, work on and rebuild the game lives in this repo. A new chat should read `docs/WORKFLOW.md` first, then `docs/HISTORY.md` and `docs/BUGS.md`.

## Docs
- `docs/GAME_DESIGN.md` the idea: loop, economy, jobs, plots, furniture, progression, events, store, social
- `docs/ARCHITECTURE.md` how the code is organised: services, signals, data keys, remotes, attributes
- `docs/UI.md` HUD, windows, sizing rules, style
- `docs/WORLD.md` the map, spawn plaza, scenery, animals
- `docs/REBUILD.md` ordered steps to recreate the game in a fresh place, and what is verified
- `docs/WORKFLOW.md` how to deploy into Studio, test, audit the UI on every device, and L's standing rules
- `docs/HISTORY.md` everything L asked for and what was built, in order
- `docs/BUGS.md` every bug found, its real cause and the fix

## Folders
- `place/` the full Studio place file, an index of every instance, and the source of every script in it
- `src/` Rojo project content (all game code and the RemoteEvents)
- `setup/` numbered Studio command-bar scripts that build the world, furniture and UI
- `tools/` Studio helpers: deploy and verify script generators, the UI audit, a debug label, fast-forward snippets
- `archive/` code that is no longer used
- `default.project.json` Rojo project file

## Code rules
`--!strict`, single quotes, tabs, service aliases (`RPS`, `SSG`, `PLS`), every Service has `:Init()`, no comments, readable enough for another dev to edit.
