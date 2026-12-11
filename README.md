# The Unremembered

A playable foundation for an isometric god game. Walk Starfall Basin as a divine avatar and shape its blocks directly. Local edits apply immediately. Large edits become Great Works that advance while world time passes.

## Play

On this Windows workspace, double-click [Play.cmd](Play.cmd). It uses the portable engine in `.tools/godot/`. To edit the project, open [project.godot](project.godot) in **Godot 4.8 Stable Standard** and press **F5**. Fresh checkouts need that version of Godot. [Official 4.8 archive](https://godotengine.org/download/archive/4.8-stable/)

| Input | Action |
| --- | --- |
| WASD, Space | Camera-relative movement and jump |
| F, Space, Shift | Toggle flight, ascend, descend |
| Mouse wheel | Zoom |
| 1–8 | Create, Destroy, Replace, Move, Copy, Raise, Lower, Infuse |
| Tab | Cycle Point, Brush, Box |
| Left mouse | Apply a point edit or drag a brush or box and release |
| Left mouse twice | Select a Move or Copy source, then click the face beside the desired destination |
| Right mouse or Esc | Clear a selection or unconfirmed Great Work |
| Ctrl+Z / Ctrl+Y | Undo / redo |
| Enter / M | Confirm a Great Work / wake or resume |
| P | Pause or resume world time |
| F5 / F9 | Save / load the local world slot |

Choose a material, brush radius and depth, or domain effect in the right panel. **Destroy** removes the pointed-at block. **Create** places a block against the pointed-at face. **Raise** and **Lower** reshape the selected columns by one layer per edit. A proposal appears when an operation changes more than 128 cells.

Try **Infuse → Life · Seed the soil** on exposed Earth, or place **Seeded earth** with Create. A tree grows after several world minutes if the space above is clear. The **Speed** button helps you watch the result.

The save includes the scenario seed, changed chunks, avatar position and flight mode, world time, scheduled growth, and the most recent Great Work. The game keeps one previous save for recovery. [Godot user data locations](https://docs.godotengine.org/en/4.8/tutorials/io/data_paths.html)

## Develop

Start with [the content guide](docs/CONTENT_GUIDE.md) to add blocks, domain recipes, or change the basin in the Godot Inspector. [AGENTS.md](AGENTS.md) and [the current build status](docs/IMPLEMENTATION_STATUS.md) document the codebase. The [design brief](docs/DESIGN_BRIEF.md) preserves the supplied plan, and the [roadmap](docs/ROADMAP.md) tracks the design phases against the current build.

On a fresh checkout without the portable editor in `.tools/godot/`, download Godot 4.8 Stable Standard and import `project.godot` from Godot’s Project Manager. Open the project and press **F5**.

Run the integration suite with the Godot console executable. Set `$godot` to your executable path. The editor import builds the global GDScript class cache for a fresh checkout.

```powershell
$godot = ".\.tools\godot\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --editor --path . --import
& $godot --headless --path . --script res://tests/foundation.gd
& $godot --headless --path . --quit-after 120
```

In a write-restricted Windows session, you can point `APPDATA` and `LOCALAPPDATA` at a writable test directory before launching Godot. Run the shortcut normally to use your usual Windows save location.
