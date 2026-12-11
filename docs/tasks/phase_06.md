# Phase 6 task · Environmental reactions

## Completed · Seeded soil and trees

Seeded earth queues a tree with a deterministic delay based on cell coordinates and world seed. Removing the soil cancels growth. An obstruction delays growth, then the system retries the location. Tree formation uses the same validation and renderer notifications as player edits. A saved world resumes due seed locations after load. The suite covers cross-chunk foliage, obstructions and save/load.

## Next · Local water settling

Define a bounded basin scenario and specify how water volume should move when a wall is removed. Track affected neighbourhoods by changed cells and advance them from the world clock. Apply volume and terrain changes through validated batches and persist any unsettled work. Verify the open/closed wall cases, interruptions by player edits, one chunk seam and a save with settling in progress. Run a frame-time profile before expanding the affected area.
