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

## Build scripts
`3_BuildHud`, `6_HudUpdate`, `7_HudV2`, `16_UIPolish`, `20_RestyleHud`, `25_RealUI`, `26_ScaleUI`, `27_HudTidy`, `29_TopPills`, `30_StairsAndHeights` in that order. Script 30 adds the HEIGHT button next to MIRROR in the build bar and the CEILING button in the HouseTools panel.
