# System interfaces

| Interface | Contract |
| --- | --- |
| `WorldData.block_at(cell)` | Returns a stable block ID, with air for cells outside scenario bounds |
| `WorldData.chunk_of(cell)` | Maps integer cell coordinates, including negatives, to a chunk key |
| `WorldData.chunk_blocks(key)` | Returns a packed material snapshot for rendering a chunk |
| `WorldData.cells_changed(cells)` | Emits once after an accepted batch commits |
| `BlockPicker.cast(data, origin, direction, distance, visible_cell)` | Returns the nearest occupied cell and entered face or null |
| `BlockSelection.resolve(shape, anchor, tip, radius, layers)` | Resolves point, cylinder brush or inclusive box to coordinates |
| `WorldOperations.plan(verb, cells, material, offset, effect)` | Produces before/after maps, optional source guards and a validation status |
| `WorldOperations.plan_batch(title, values)` | Builds a validated plan for explicit system-driven cell states, such as a growing tree |
| `WorldOperations.apply(edit)` | Commits after revalidating the whole transaction and returns an error string or empty success |
| `WorldOperations.undo()/redo()` | Replays the most recent compatible transaction with current-state validation |
| `WorldClock.advance(real_seconds)` | Accumulates world time and emits one tick per game minute, up to the per-step budget |
| `GreatWork.advance(operations)` | Advances a confirmed plan, checks its next cells and tracks accepted changes and conflicts |
| `PlantGrowth.advance(minute)` | Processes a bounded number of due seeds, retries obstructions and uses the edit system to grow trees |
| `WorldSave.write()/load_slot()` | Stores or reconstructs a world, including clock and project state, using a versioned binary slot |

Use `WorldOperations` to edit the active world. The validated project executor and save reconstruction are the lower-level callers of `WorldData.apply_cells()`.

## Edit semantics

- Point uses the targeted cell. Create offsets that cell along the picked face. A brush applies a horizontal disc through the configured number of layers downward. Dragging combines the brush stamps into one transaction. Box gestures use inclusive bounds between press and release.
- Move and Copy select sources first. The second click aligns the source reference cell with a face-adjacent destination. An obstructed destination rejects the plan. Move supports overlap with its original source and captures dependencies before applying changes.
- Raise and Lower work on columns. Raise adds a surface layer and Lower removes an eligible exposed terrain block. Current materials determine eligibility. The prototype has no slope or falloff model.
- Infuse chooses a tag-to-material rule from a domain definition. Eligible cells become ordinary block edits and share the same undo, scheduling and persistence path.
- Seeded earth requests a tree after 18–24 game minutes. Saplings need three clear cells above the soil. Blocked growth retries later and removing the seed cancels its scheduled entry. Growth is a simulation event and does not add an undo entry.
- Selections allow up to 16,384 target coordinates. Transactions with more than 128 changed cells require confirmation. Undo history stores 48 transactions per session.
- Great Works batch terrain edits incrementally. Large transfers commit as a single validated change at the end to preserve source/destination consistency. Cancellation retains accepted cells as an undoable edit. Conflicting cells on incremental projects are skipped. An atomic transfer conflict rejects the whole transfer.
- The starter UI supports one active Great Work. A loaded work pauses until resumed. A project snapshot retains accepted cells and its cursor. Session undo history clears on load.
