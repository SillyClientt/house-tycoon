# The place file

- `DesignAHouse.rbxl` is the full Studio place saved by L on 30 Nov 2026 (binary). Open it in Studio, or publish it to a new place to get the whole game: map, furniture models, UI, sounds and code.
- `TREE.md` is a readable index of every instance (name and class) so a chat can find things without opening Studio.
- `SCRIPTS.md` lists every script in the place.
- `scripts/` holds the source of every script in the place, laid out by its path in the place. The game code in `src/` matches these files (checked when this was saved). The extra scripts are the team's base modules and packages that only live in the place.

Regenerate the index after saving a new place file:

```
python3 tools/rbxl_tree.py place/DesignAHouse.rbxl place/
```

It needs `pip install lz4 zstandard`. Re-extracting `scripts/` is done the same way (see the commit that added this folder).
