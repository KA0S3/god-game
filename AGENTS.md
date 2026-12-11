# AGENTS.md

## Project Identity

This is a low-poly 3D isometric god simulation game built in Godot 4.8 Stable using typed GDScript.

The player controls a divine avatar capable of directly manipulating the fundamental building blocks of the world.

The primary gameplay is world manipulation. Civilisation, villagers and world history are autonomous supporting simulations.

Read these documents before substantial work:

- docs/GAME_DESIGN.md
- docs/ARCHITECTURE.md
- docs/ROADMAP.md
- docs/SYSTEM_INTERFACES.md

## Core Design Rules

1. The player is a powerful god from the beginning.
2. Basic block manipulation must always be available.
3. Domains expand world interactions; they are not restrictive classes.
4. Small world modifications are immediate.
5. Large world modifications use persistent Great Works.
6. World time continues during meditation.
7. Villagers and settlements evolve independently.
8. The game is not a survival game.
9. Do not introduce conventional mana, hunger or stamina requirements for divine manipulation.
10. Never design systems that contradict these principles without explicit approval.

## Architecture Rules

1. Use typed GDScript.
2. Keep simulation data separate from presentation.
3. Keep block and chunk data separate from GridMap.
4. Use Godot Resources for reusable content definitions.
5. Use runtime data structures for changing simulation state.
6. Maintain one clear owner for each data category.
7. Use direct system interfaces for requests.
8. Use signals for notifications.
9. Do not make EventBus responsible for all communication.
10. Avoid enormous manager scripts and duplicated system logic.

## World Rules

1. Use chunk-based 3D world storage.
2. Never hard-code a maximum playable map size.
3. Keep block definitions data-driven.
4. Update only modified chunks and relevant neighbours.
5. Preserve modified world data when unloading chunks.
6. All world manipulation must use the shared operation system.
7. Rendering systems must never own gameplay state.
8. GridMap is a rendering and collision representation, not the source of truth.

## Divine System Rules

1. Do not hard-code a maximum number of domains.
2. Domains must be data-driven.
3. Use shared effect resolution.
4. Support blocks, entities, materials and environmental targets.
5. Keep operations separate from domain effects.
6. Make domain interactions extensible.
7. Do not implement every ability as a unique custom script.
8. Basic player manipulation must not depend on a mana resource.
9. Large transformations must use the Great Work system.

## Simulation Rules

1. Never run full-world simulation every rendered frame.
2. Use the central SimulationClock and scheduler.
3. Schedule systems according to their required update frequency.
4. Process changed regions and affected entities.
5. Stagger villager AI decisions.
6. Use persistent villager action plans.
7. Never impose arbitrary global population caps.
8. Use simulation LOD when necessary.
9. Make simulation outcomes reproducible through controlled seeds.
10. Do not manipulate the active SceneTree from worker threads.

## AI Development Workflow

Before modifying code:

1. Read applicable documentation.
2. Inspect the current implementation.
3. Identify dependent systems.
4. Define the smallest complete implementation.
5. Identify tests and acceptance criteria.

During development:

1. Work on one defined feature at a time.
2. Preserve existing behaviour.
3. Avoid unrelated refactoring.
4. Use clear interfaces and typed data.
5. Include error handling.
6. Do not introduce unnecessary dependencies.
7. Do not create placeholder features and claim completion.
8. Do not advance into another roadmap phase without instruction.

After development:

1. Run relevant automated tests.
2. Run a headless project validation.
3. Launch the game when visual verification is required.
4. Inspect the Git diff.
5. Update relevant documentation.
6. Report completed functionality.
7. Report actual test results and known limitations.

## Performance Rules

1. Profile before complex optimisation.
2. Avoid whole-world scans.
3. Avoid rebuilding unaffected chunk geometry.
4. Avoid unnecessary navigation recalculation.
5. Use worker threads only for safe independent operations.
6. Keep SceneTree changes on the main thread.
7. Ensure long-running operations can be saved and resumed.

## Definition of Done

A feature is not complete because source code exists.

It must:

- Work in the running project.
- Integrate with existing systems.
- Pass relevant tests.
- Preserve existing functionality.
- Handle expected edge cases.
- Have documented interfaces where necessary.
- Have a truthful implementation report.
