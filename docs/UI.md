# UI

The UI is real StarterGui UI (not code-built). The scripts in `setup/` create it; the modules in `Modules/Services/Interface` wire it up.

## Sizing rules
- Everything uses Scale, never Offset, for size and position.
- Windows use `UIAspectRatioConstraint` and centred AnchorPoints so they fit phones, tablets and laptops.
- Every GuiObject has a `RefSize` attribute (reference screen 1100 x 662). `INT_UTILS.GetRefSize` reads it. `setup/26_ScaleUI.lua` converted the original Offset UI to Scale; `archive/Scale.lua` is the converter.

## Style
`ThemeConfigs`: Ink 42,30,63; Cream 255,244,224; Paper 250,236,210; named colours Coral, Berry, Violet, Sky, Plum, Leaf, Sun, Cherry, Teal, Night. Chunky rounded candy look, uppercase labels, icons from `IconConfigs`.

## HUD
- Money counter with animated Rewarded / Deducted feedback.
- `TopBar` frame near the very top of the screen holds `EventPill` (large, hidden unless an event is active) and `Gift` (small free gift button).
- Left column menu, build bar while building, job board windows, catalogue (furniture shop with filters), profile (professions), daily window, store (passes, Dirhams, boosts), settings, guide, notifications, celebration banner.
- Event popup has a Close button and closes itself after 2 s if not opened.

## Device fit
- HUD and windows use Scale, AnchorPoint and UIAspectRatioConstraint.
- The event, free gift and group pills live in their own ScreenGui `TopPills` with `ScreenInsets = TopbarSafeInsets`, so they sit in the Roblox top bar row on every device instead of being pushed off screen. `TopPills` is saved disabled because Studio's edit view has no top bar, which made the pills fill the middle of the screen; `Interface/Tutorial.lua` turns it on as soon as the player joins, so the pills always show in game, tutorial included.
- `Interface/Canvas.lua` replaces AutomaticCanvasSize on every ScrollingFrame with a CanvasSize computed from the layout's AbsoluteContentSize plus padding, so the last row is never cut off. Sizes that use Scale along the scrolling direction (grid cells, chips in a row, list padding) are pinned to pixels from the visible window, otherwise they grew with the canvas (the shop tabs became huge on phones).
- The tutorial card shrinks to fit between the profile card and the right edge on narrow screens, and hides while the hand points underneath it.
- The placing colour panel (`HUD.PlaceColour`) sits just above the HouseTools floor bar; it grows to at least 260 px wide on small screens so swatches are big enough for fingers, and shrinks (to half at most) when there is no room.
- On touch screens the money card and the BUILT/RENTED chips stack on the left above the thumbstick (they used to sit beside the menu and collided with the floor bar while building). Money and chips are nudged right if any of their art would poke off the left edge.
- Checked with the Studio device emulator (layout audit for every window plus visual checks) on the desktop sizes (Current device, HD 1080, VGA 640x480, 720x450), iPhone 17 Pro, iPad 10th generation and PS5. Real hardware has not been checked.

## Build scripts
`3_BuildHud`, `6_HudUpdate`, `7_HudV2`, `16_UIPolish`, `20_RestyleHud`, `25_RealUI`, `26_ScaleUI`, `27_HudTidy`, `29_TopPills`, `30_StairsAndHeights`, `31_TopPillsAndPaint`, `33_Tutorial`, `34_PlaceColour` in that order. `32_BoardsAtSpawn` moves the leaderboards around the plaza. Script 30 adds the HEIGHT button next to MIRROR in the build bar and the CEILING button in the HouseTools panel.
