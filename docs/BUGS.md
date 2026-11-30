# Bugs found and how they were fixed

Each entry: what L saw, the real cause, the fix, and the lesson. Newest first inside each area.

## Building and smashing
- **Floating floors and roofs visible outside build mode but invisible in build mode, so they could not be smashed.** Cause: they sit on floor 2 or higher. In build mode `ViewServiceClient.getFade` hides every story above the current one, and smash only ray-cast the current story's `Builds`. Fix: in SMASH mode with VIEW: OUTSIDE all stories stay visible (`smashing` flag in ViewService), and `BuildServiceClient.sightRaycast` casts through the world (excluding the character and `Workspace.Temp`), skipping parts with Transparency >= 0.95 or LocalTransparencyModifier >= 0.9, so smash hits the first thing the player can actually see on any story of their own lots. Lesson: tools must act on what is on screen, not on the story the UI thinks you are on.
- **Roof could not be smashed.** Cause: the ray hit roof trims (`Trims` folder), which have no cost and were ignored. Fix: `getTrimRoof` maps a trim hit to the roof cell under it (by cell key, the trim's `Cell` attribute, or the nearest roof within 1.5 cells).
- **Stairs were blank in the shop and could not be placed.** Cause: four stair models were missing from `Assets.Furniture`. Fix: rebuilt them (`setup/30_StairsAndHeights.lua`) and stairs stretch to the lot's ceiling height (`FurnitureUtils.Stretch`).
- **Wall and ceiling heights.** Added per-wall Rise (FULL, 3/4, HALF, LOW; H key / HEIGHT button) and per-story Ceiling (10/12/14/16; C key / CEILING button). Upper stories restack (`BuildUtils.Restack`), stairs and roofs follow, saves store both.

## Stairs and camera
- **Stairs glitch when the camera moves.** Cause: Roblox's Poppercam pulls the camera in front of any opaque part with CanCollide on between the camera and the player. Thin rails, stringers and posts kept popping the camera into the stairs. Fix: `FurnitureUtils.SoftenStairs` (run in `CreateModel` for every `Hole` item) turns CanCollide off for everything except steps (parts lying flat and at most 2.5 studs thick), WedgeParts and TrussParts. Lesson: decorative parts near walkable paths should not collide.

## Characters
- **Kids' avatars were tiny ("every character must be full size").** Cause: avatar scales below 1 and short-leg or mini body bundles (the test avatar was 3.95 studs tall with hip height 0.55). Fix: `PlayerServiceServer.fullSize` on CharacterAppearanceLoaded sets Height, Width, Depth and Head scale to 1 and BodyType and Proportion to 0; if the body is still under 4.6 studs it sets Torso, arms and legs to 0 (standard parts). Head, face, clothes and accessories stay. Residents no longer have a small KID size.
- Game Settings avatar scaling cannot be read or set from the command bar (no permission), so it is done in code.

## UI that broke on some screens
- **Shop category tabs were huge on phones (3 per row).** Cause: `Interface/Canvas.lua` replaced AutomaticCanvasSize with a manual CanvasSize. Inside a ScrollingFrame, Scale sizes are relative to the canvas, so a grid cell of 0.13 width grew with the canvas, which grew with the cells (feedback loop). Fix: on the scrolling axis Canvas pins grid cells, cell padding, list children and list padding to pixels computed from the visible window (`AbsoluteWindowSize`), remembering the original scale in attributes so it re-pins on resize. Lesson: never let content size depend on the canvas it sizes.
- **BUILT / RENTED chips covered the FLOOR panel in build mode on phones.** Cause: on touch, `Devices.lua` moved the chips beside the menu, where the HouseTools panel appears. Fix: on touch the chips sit under the money when there is room above the thumbstick (74% of the height), otherwise beside the menu.
- **Money coin and chip icon poked off the left edge** (iPad, PS5, desktop). Fix: `Devices.place` measures how far any child sticks out to the left and shifts the frame right just enough. It only sets Position when it changes (setting it every second made it flicker).
- **Furniture colour panel too small to tap on phones and hidden under the floor bar.** Fix: `PlaceColour.lua` puts the panel just above the HouseTools panel and scales it to at least 260 px wide, capped by the free height and 60% of the width.
- **FREE GIFT and JOIN GROUP filled the middle of Studio's edit view.** Cause: `TopPills` uses `ScreenInsets = TopbarSafeInsets`; in edit mode there is no top bar so the safe area is the whole screen. Fix: `TopPills` is saved disabled and `Interface/Tutorial.lua` enables it when the player joins.
- **Top bar sat at negative Y and was cut off at 1080p.** Fix: moved the pills into their own `TopPills` ScreenGui with TopbarSafeInsets.
- **Group pill showed the wrong labels.** Fix: `Icon.Text = ''`, `Label.Text = 'JOIN GROUP'`. Members do not see the pill (they already get the bonus).
- **ScrollingFrame AutomaticCanvasSize sometimes cut the last row.** Fix: `Interface/Canvas.lua` computes CanvasSize from the layout's AbsoluteContentSize plus padding (see the feedback-loop fix above).
- **Tutorial card overlapped the profile on 4:3 screens.** Fix: `placeCard` shrinks the card to fit between the profile and the right edge.
- Known and left: on PC Roblox's own player list covers the staff-only +10,000 DH button.

## Tutorial (kids do not read)
- Long text did not work for kids. Rewritten: one icon plus two or three words per step, a hand that taps or drags the exact spot, glowing buttons, yellow ghost lines for walls.
- **Practice room hidden behind the job board, the hint card or tall walls.** Several attempts. Final: `pickCorner` waits until the build camera has settled (1.5 s after build mode starts, read from `BLD_Client:GetMode()`, because ModeChanged was not reliable for this), then scores every 2x2 spot by how far each corner is inside the board's screen rectangle (all board parts projected, plus 30 px) and how far from the screen centre. The card hides during the wall drag, ghosts are 1.5-stud lines on the ground, and walls are asked for farthest first so a built wall never hides the next one.
- **Glow on LET'S GO missing.** Cause: tagged buttons exist on every lot's board; the first found was another board's. Fix: match the SurfaceGui Adornee to the focused board.
- **Focus overlay blocked the BACK button.** Fix: `Interactable = false` on the Focus and Finger frames.
- **Daily window popped up during the tutorial and over the final tour.** Fix: windows stay locked until the tour ends; the tour also stops placing, closes the catalogue and leaves the board first.
- **Card covered the spot the hand pointed at (roof, read board).** Fix: the card hides whenever the tap spot is within its rectangle plus a margin.
- **Window could replace the door, so the house could never sell.** Cause: the highlighted window wall was next to the door and a slightly-off tap hit the door. Fix: the window goes on the plain wall farthest from any opening that the camera can see (ray test) and that is not tucked against the board. Ghost parts are CanQuery false so they never catch build clicks.
- **Shop search "BED" showed the wrong bed.** Fix: search "COZY BED" and scroll the target into view (`scrollTo`), same for the SELL button on the board.
- **Kids stuck in build mode at the sell step.** Fix: if building or placing during the Client or Sell step, the hint is "TAP STOP!" on the STOP button.
- **"A house is done! Go to its board" banner covered the build area.** Fix: `Banner.lua` stays hidden while `TutorialStep` is set and not 99.

## Data and streets
- **Players should claim a street on rejoin, not get one automatically.** Fix: `SaveServiceServer.loadPlayer` restores houses only after a street is claimed.
- DataService uses ProfileStore index `Public v0`. Changing it wipes everyone.

## Analytics, economy and Studio quirks
- The repo's `EffectsUtils` was a simplified copy; the place runs the team's fuller version (pooled sound attachments in `Workspace.Temp`, droplet effects). Found by comparing the saved place with the repo; the repo now uses the place's version. Lesson: compare the place file with `src/` when a new one arrives.
- A Luau `if ... then pcall() else false, nil` multi-value if-expression does not work; rewritten with an explicit `continue`.
- `Interface/init.lua` and the FillRoom / FillRoof remotes were missing from the repo; added.
- The command bar needs the Run button (Enter only adds a new line when the bar is expanded).
- HTTP requests are off in the place; deploy scripts turn HttpEnabled on and back off.
