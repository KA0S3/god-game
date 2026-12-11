# Architecture

The standard Godot engine is pinned to **4.8 Stable**. The foundation uses typed GDScript, Compatibility rendering, Godot Resources for authored content and plain runtime objects for simulation state. [Godot 4.8 archive](https://godotengine.org/download/archive/4.8-stable/)

```mermaid
flowchart LR
    Input[Avatar and editor input] --> Plan[Selection and operation planning]
    Rules[Block and domain Resources] --> Plan
    Plan --> Tx[Validated block transaction]
    Tx -->|Local| Data[World data]
    Tx -->|Large| Work[Great Work]
    Clock[Fixed-step world clock] --> Work
    Work -->|Validated batches| Data
    Clock --> Plants[Scheduled plant growth]
    Data -->|Changed soil| Plants
    Plants -->|Validated growth| Data
    Data --> Render[GridMap chunk projections]
    Data --> Save[Versioned snapshots]
    Work --> Save
    Clock --> Save
```

## State and ownership

| Owner | Responsibility |
| --- | --- |
| `game_world.gd` | Scene composition, avatar and camera coordination, time mode and project controls |
| `WorldData` | Generated chunk baselines, sparse overrides and change notifications |
| `StarterTerrain` | Seeded terrain, stream channel, crater, trees and anchor placement |
| `BlockCatalog` | Stable material IDs, tags and physical traits defined by Resources |
| `ChunkRenderer` | Active GridMaps, collision and changed-cell refreshes |
| `WorldEditor` | Pointer targeting, selection gestures and operation previews |
| `WorldOperations` | Planning, preconditions, atomic commits and bounded session history |
| `WorldClock` / `GreatWork` | Calendar, fixed-step ticks and persistent transformation progress |
| `PlantGrowth` | Due-minute queues for seeded terrain and local validation before growth |
| `WorldSave` | Save encoding, validation, rotation and recovery |

The root node in `scenes/world.tscn` supplies the block catalog, domain definitions, initial seed, scenario bounds and render radius. [Content guide](CONTENT_GUIDE.md)

## Coordinate and rendering rules

Cells occupy unit cubes in world space. Integer coordinates identify the minimum corner. Chunks are 16³ with floor-style division for negative coordinates. Packed arrays hold deterministic base IDs and sparse per-chunk overrides store the difference, including removed blocks. The default playtest scenario spans 64 × 64 horizontally and 32 vertically. Scenario bounds are configurable on the main scene.

The scene keeps a configurable radius of chunk columns, with one GridMap per loaded vertical chunk. Surface cells participate in rendering and solid surface cells provide collision. Neighbour checks cross chunk seams. World-data change signals refresh the touched cells and their six face neighbours. Camera rays traverse the authoritative data directly, so a visible fluid cell can be picked and an edit can be targeted as soon as it commits.

## Time and persistence

A game minute advances every 0.625 real seconds at normal speed. The fixed-step clock runs from the physics loop with a catch-up budget. Each tick advances active Great Works first, then processes scheduled plant growth. Plant growth subscribes to changed cells and only processes due locations, with a budget of 24 queue entries per tick.

The versioned local slot stores a checksummed binary snapshot with packed per-chunk edit pairs. It stages writes via a temporary file and keeps the previous save as a backup. Save decoding reconstructs candidate data before replacing the active world. Production persistence can separate chunk files and add a manifest when world size requires regional disk streaming. Treat the baseline generator version and stable block IDs as part of the save format.

## Extension order

Use the transaction and change notification interfaces for new mutations. Add reusable changes through the domain Resources and effect resolution. Reserve dedicated owners for persistent environment state, entity identity, individual tasks, settlement inventories and the Chronicle as those systems arrive. Schedule updates in world-time order and keep rendering as a subscriber.
