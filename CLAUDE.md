# house-tycoon: instructions for Claude

> **Playbook first:** before any work, read `roblox-toolkit/docs/PLAYBOOK.md` in `SillyClientt/portfolio-pieces`
> (attach it with read access if it isn't here). It has the first-build rule, the art pipelines and every lesson
> from our other games. After the session, add what you learned to `roblox-toolkit/docs/LESSONS-LOG.md` there.
> This repo's own rules below win where they differ.

> **ForgeGUI images:** never upload, import or commit one before running `tools/forgegui_clean.py` and getting `FORGEGUI_CLEAN OK`. Full rule below.

## ForgeGUI images: mandatory cleanup (read every time)

ForgeGUI (forgegui.com, connected as the ForgeGUI MCP) leaves green-screen edges, big empty margins and duplicate files on the images it makes. **Every ForgeGUI image must be cleaned before it is uploaded, imported into Studio, committed or shown as finished.** This is a hard rule, not a suggestion.

1. Save the downloaded images into one folder, for example `forgegui/raw/`.
2. Run the cleanup script on that folder. Add `--fill` when there are bars (health, stamina, stat, progress):
   ```
   python tools/forgegui_clean.py forgegui/raw --fill
   ```
   If Pillow or numpy is missing, run `pip install pillow numpy` and run the script again.
3. Use **only** the files in the `cleaned/` folder the script writes. Never upload or import the raw files.
4. The step is done only when the script ends with the line `FORGEGUI_CLEAN OK`. If it prints `FAIL` or `FORGEGUI_CLEAN FAILED`, fix the image (or regenerate it) and run the script again. Do not continue until it passes.
5. In your reply, paste the script's report lines (the PASS/SKIP lines and `FORGEGUI_CLEAN OK`) as proof. If the report is missing, the cleanup did not happen.

What the script does: removes the green fringe, crops each piece to its content with 4px padding, skips exact duplicates, and with `--fill` cuts the coloured fill out of each bar into `<name>_fill.png`. To make a working bar in Studio, put the bar frame on top and the `_fill` image behind it inside the bar area, then script the fill's width. Frames are not 9-slice ready: set `SliceCenter` before stretching them, or keep them near their original shape.
