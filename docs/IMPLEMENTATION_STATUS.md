# Implementation status

## GitHub handoff

- Exposed the block catalog, domain list, world seed, scenario bounds and render radius on the main scene. [Content guide](CONTENT_GUIDE.md)
- Imported a copy containing only the publishable files, with no existing Godot cache. It passed **55 checks** and a 120-frame headless launch on Godot 4.8 Stable. The added check verifies that a domain configured on the scene appears in the editor HUD.

## 11 December 2026 · Playable foundation

Built the Godot project and initial Git repository from an empty folder. The first scene opens on a seeded crater in Starfall Basin with a river and stands of trees. You can walk, jump or fly, target blocks, work across chunk seams and edit through one set of transaction rules. The same plans support immediate edits and timed, interruptible Great Works.

The current build stores 15 material definitions and eight tag-driven effects across Earth, Water, Flame and Life. Seeded soil grows trees on world time, with local obstruction checks and a saved growth schedule. Fluid flow, combustion, weather, villagers, settlements, Chronicle records, discovery and mastery are planned in the design brief.

### Decisions made for this build

- Followed the detailed orthographic camera specification in the design brief. Added flight as a quick way to explore and reach elevated edits.
- Chose a fixed starter seed, a configurable basin boundary and a configurable GridMap radius. The initial renderer draws exposed cells from the world model and updates touched neighbours at chunk seams.
- Implemented a single local save slot with recovery and one concurrent Great Work. Used a dependency-free engine-native integration suite while GdUnit4’s published matrix lists a Godot 4.8 development build. [GdUnit4 compatibility table](https://github.com/godot-gdunit-labs/gdUnit4#compatibility-overview)
- Used simple volume-based timing, eight-times meditation speed and cell conflict checks. Multi-block transfers resolve atomically to keep structures coherent.
- Domain effects transform materials through shared eligibility and resolution. Seeded soil is the first autonomous environmental consequence, with simulation scheduled after Great Works on each tick.

### Verification

- Godot `4.8.stable.official.6b1d9928d` imported the project and completed a 120-frame headless launch. The Windows sandbox denied access to the system root certificate store, which Godot logged at startup.
- The foundation suite passed **54 checks**. It covers picking and physics in the main scene, edit history, chunk seams, GridMap updates, work confirmation and interruption, flight restoration, backup recovery, and growth across save/load.
- The game rendered on the Windows OpenGL Compatibility driver. Visual inspection verified the opening HUD, unobstructed avatar, anchor, basin and river. The first render revealed trees obscuring the player at spawn. The final terrain leaves a clear view into the basin and the avatar has a small overhead marker.
- Git is initialized on `main`. The reviewed source files are in the workspace and ready for the first commit.
