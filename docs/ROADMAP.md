# Roadmap

The phase breakdown and scope come from the [design brief](DESIGN_BRIEF.md). A playable path across early phases was built to exercise their shared interfaces.

| Phase | Status | Delivered and remaining |
| --- | --- | --- |
| 0 · Project foundation | Implemented | Godot, Git, documentation, runnable scene, engine-native tests, clock and save proofs. GdUnit4 adoption awaits a compatible pinned release or pin verification. |
| 1 · Avatar and first world | Playable | Humanoid, movement, flight, fixed orthographic follow and zoom, targeting and crater. Opening sequence and art pass remain. |
| 2 · Editable block world | Playable foundation | Seeded chunks, GridMap, collision, visual streaming, 15 block materials, terrain queries and local save. Functional shapes, larger content library and regional disk persistence remain. |
| 3 · Universal manipulation | Playable foundation | Point, brush and box, preview, create/destroy/replace/move/copy/raise/lower/infuse, batching and history. More target types, brush falloff, and scale profiling remain. |
| 4 · Domains | First shared effects | Resource-driven Earth, Water, Flame and Life material transformations. Storm, compound effects, entity targets, discovery and mastery remain. |
| 5 · Time and Great Works | Playable foundation | Calendar, pause/speed, preview and confirmation, meditation, progressive work, interruption, resumption, conflicts and persistence. Duration-based free meditation, support modifiers and multiple work management remain. |
| 6 · Environment | First autonomous loop | Seeded soil matures into a tree through a bounded world-time schedule with retries and save/load. Local water flow, heat/fire, weather and richer growth remain. |
| 7 · Autonomous villagers | Planned | Entity identity, grid A*, persistent utility tasks, needs and local reactions. |
| 8 · Civilisations and history | Planned | Autonomous settlements, shared stocks, food, buildings, families, development, beliefs and the Chronicle. |
| 9 · Scaling and release loop | Planned | Save migration and regional storage, simulation LOD, profiling, art/audio polish, tutorial and full playthrough. |

Read [current implementation status](IMPLEMENTATION_STATUS.md) for verified behavior and scope decisions. The [environment task file](tasks/phase_06.md) records the completed loop and how to extend it.
