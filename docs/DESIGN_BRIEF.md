Right. I was drifting towards a civilisation simulator with a god character bolted onto it. That's not the game.

The actual game is **a first-person/third-person god simulator in which the player has near-absolute authority over the world's underlying building blocks.**

You walk through the world and manipulate reality directly. You can change an individual block, reshape a cliff, redirect a river, create a forest or eventually undertake something enormous like raising a mountain range.

The world and its inhabitants continue living independently, but they are there to give your actions context, consequences and meaning. They are not the main gameplay interface.

I'm making that distinction the foundation of the new plan.

The most important design decision is that there should be **one manipulation system with different scales of operation**, rather than separate systems for placing blocks, casting spells, terraforming and performing enormous miracles. A small action and a world-changing action should use the same underlying rules, with different ranges, precision, costs and time commitments.

# **PROJECT PLAN: THE UNREMEMBERED**

*Working title — low-poly isometric god simulation*

**Project objective:** Build a 3D god simulation in which the player controls a human-shaped divine avatar and directly manipulates the fundamental building blocks of a living world.

The player should feel as though they can rewrite reality itself. They can alter individual blocks, change materials, create structures, reshape terrain, manipulate natural forces and eventually perform enormous world-changing acts.

The civilisation is a secondary autonomous simulation. It gives the player a living world to influence, but the primary gameplay is always the player's direct manipulation of that world.

# **PART I — DESIGN DECISIONS**

## **1. The chosen game format**

[Deisim | Deku Deals](https://images.openai.com/static-rsc-4/4utGafBpG5FZJiJcJcb_yzqnpxbg9KwwySKjoikKkMK7cNW2chKFdAUaC4NPQZA35jQLFm7k4Ezbir5ijS9xtAixTGVBTSqIw4TMMvv4p1vVPoItTrHiLTbWJ7BEuOXXteEA2DAiQKksQEJJKFWHnKgBOaQmNGoLEYI5OQjXT28?purpose=inline)

[3D Game Environment. Done in Blender 3D. :: Behance](https://images.openai.com/static-rsc-4/sF_s_xzbmMPBAlLkLHcm1L_sB_p-p2eZnJEQ134LM6pJ3Z2dolVi4H8dur3fgiRwmunp8ejG-p-UpDqGpM_915j1W1L4LXl5GFWBVhZRxeLr9gCA4b4cGblWP0J4bOUi23eGUoGLvGFVvbTIaBrcWTvTU3xDBD6jk7oHCeryDBg?purpose=inline)

[Deisim on Steam](https://images.openai.com/static-rsc-4/5OGPCyS30AITm929npWexF2ph2Fflp-XrNjdnopVAHUfqXpmZEIlBuGRN6qGoFFmJaLsQ58yY94M5z42ulea4NlEFYv-fPAowg2NNXqJ3YqY93h5b4UQ_B-UbXXzCaX5p0XyyWbURsJDFw_gQ55BkKpV9rsjm8ngzsCFuW9d5pA?purpose=inline)


## **Orthographic isometric 3D**

Selected approach

A fully 3D world viewed from a fixed, elevated isometric-style camera. The avatar remains visible in the environment.

This is my recommendation over first-person, third-person or 2D.

| Feature            | Decision                                     |
| ------------------ | -------------------------------------------- |
| Game type          | 3D god simulation                            |
| Camera             | Orthographic isometric                       |
| Visual style       | Low-poly, stylised, block-based              |
| Player             | Visible humanoid avatar                      |
| Movement           | WASD, camera-relative                        |
| Targeting          | Mouse raycasting                             |
| World manipulation | Mouse click and drag                         |
| Zoom               | Mouse wheel                                  |
| Camera rotation    | Fixed initially; optional 90° rotation later |
| World              | Fully editable 3D block grid                 |
| Gameplay focus     | Direct world manipulation                    |

The camera should follow the avatar, with a fixed elevated angle and the ability to zoom out substantially when performing larger operations.

Avoid complicated camera controls, climbing systems, first-person interactions and unnecessary character animation during initial development.

**Why this choice?**

- It keeps the player visible without requiring sophisticated character-camera mechanics.
- It provides a good view of the blocks being manipulated.
- It makes mouse-based world editing intuitive.
- It is relatively straightforward to implement and test with AI.
- The visual style works with simple low-poly models and reusable assets.

## **2. The central gameplay philosophy**

There are four rules that govern the entire project.

**Rule 1: The player controls the world, not a collection of predefined spells.**

The player interacts with universal world operations: create, destroy, move, replace, transform, reshape and influence.

Domains change what these operations can accomplish.

**Rule 2: Small actions are immediate. Large actions take time.**

Moving a stone block should be instantaneous. Raising a mountain range should be a major undertaking that requires meditation and time.

**Rule 3: The world is autonomous, not dependent on the player.**

People live, build, reproduce, die, develop technologies and change their surroundings independently.

**Rule 4: The game is about possibility, not restrictive resources.**

No conventional mana bar, hunger meter or forced worship economy. Basic world manipulation is the player's inherent ability.

There can be consequences, time requirements and contextual restrictions on specific advanced manifestations, but the player should never feel like an ordinary character who happens to possess a few magical abilities.

## **3. Engine and development technology**

[Godot Engine - Press Kit Godot Engine Logo Png,Vindictus Icon 16x16 - free transparent png images - pngaaa.com](https://images.openai.com/static-rsc-4/rudP-x39zeoxOEArTXH8Y_gwik4lfE1cf99FWPZlRlpB8a3bssDsyT00BpT8Zkp2YeJ7ZfzE45xcE_E11fr2x04ZoOGLrcJrJEZ5JTBjGJeAy_9YAG40NqArZLrTJUsTHGn_43AmkbWC-5jtbTmPzEoGWc8XZe_t4oNwV9DxrLs?purpose=inline)

**Godot Engine 4.8 Stable**

Recommended

Released 10 December 2026

The current stable release is Godot 4.8. Use the standard non-.NET version, with typed GDScript as the primary language. Pin the engine version and project dependencies rather than allowing the AI agent to change versions automatically.





| Component               | Selection                                   |
| ----------------------- | ------------------------------------------- |
| Engine                  | Godot 4.8 Stable                            |
| Language                | Typed GDScript                              |
| Rendering               | Godot 3D                                    |
| World representation    | Chunked 3D block grid                       |
| Initial block rendering | GridMap + MeshLibrary                       |
| Character               | CharacterBody3D                             |
| Camera                  | Orthographic Camera3D                       |
| Navigation              | Grid-based A\*                              |
| Data definitions        | Custom Godot Resources                      |
| AI                      | Utility AI with persistent tasks            |
| Version control         | Git                                         |
| Testing                 | GdUnit4, version verified against Godot 4.8 |
| AI coding instructions  | AGENTS.md                                   |

**Important rendering decision:** Start with Godot's built-in GridMap, not a custom voxel rendering engine.

GridMap is designed for placing 3D meshes on a grid, supports collision and uses internal spatial octants for rendering and physics. It is a suitable starting point for a block-building game.


Godot Engine (latest) documentation in English+1



Keep the actual simulation data separate from GridMap. GridMap is only the visual and physical representation.

Only introduce custom chunk meshing if profiling proves the initial renderer cannot meet the game's performance requirements.

This avoids spending months building a custom renderer before the game is playable.

# **PART II — THE CORE GAME SYSTEMS**

## **4. Universal world manipulation**

This is the most important system in the entire game.

Everything the player does to the world should be processed through one universal manipulation architecture.

The player selects a target, chooses an operation, applies a domain where appropriate, and the world resolves the outcome.

### **4.1 Universal operations**

These are the foundational verbs.

| Operation     | Function                                              |
| ------------- | ----------------------------------------------------- |
| Create        | Create a block, material or supported object          |
| Destroy       | Remove blocks or objects                              |
| Replace       | Change one material or block into another             |
| Move          | Relocate blocks and objects                           |
| Copy          | Duplicate eligible blocks and structures              |
| Reshape       | Modify terrain and formations                         |
| Raise / Lower | Move terrain surfaces vertically                      |
| Infuse        | Apply domain properties to targets                    |
| Influence     | Affect environmental or biological properties         |
| Restore       | Return damaged or altered targets to a selected state |

These are not individual spells. They are universal operations supported by the world engine.

For example, the player can select a stone block and use Move to reposition it.

They can select an entire area of stone and perform the same operation on every eligible block.

The operation remains the same; only its target and scale change.

### **4.2 Target selection**

Support multiple targeting methods.

| Targeting method  | Use                                   |
| ----------------- | ------------------------------------- |
| Single block      | Exact individual editing              |
| Brush             | Circular or square area influence     |
| Box selection     | Select a volume of blocks             |
| Line              | Affect blocks along a line            |
| Region selection  | Select connected blocks               |
| Surface selection | Affect terrain surfaces               |
| Entity selection  | Target villagers, animals and objects |

For the initial implementation, prioritise single blocks, brushes and box selections.

The others can be added without changing the core architecture.

### **4.3 Brush settings**

Brushes should have:

- Radius.
- Shape.
- Strength or intensity where applicable.
- Vertical range.
- Falloff.
- Target filters.
- Domain selection.

Provide a live preview before executing major changes.

A brush should be able to:

- Add blocks to an area.
- Remove blocks from an area.
- Replace all eligible material within an area.
- Raise or lower an area.
- Apply a domain effect to an area.

### **4.4 Manipulation pipeline**

~~~mermaid
flowchart TD
    Target[Mouse target or selection] --> Resolve[Resolve targets]
    Resolve --> Choose[Choose operation and optional domain]
    Choose --> Preview[Generate preview and validate]
    Preview --> Scope[Calculate scale and time]
    Scope -->|Immediate| Apply[Apply world transaction]
    Scope -->|Large| Work[Create Great Work]
    Work --> Process[Progress over world time]
    Process --> Apply
    Apply --> World[Update world data]
    World --> Related[Notify renderer and related systems]
~~~

All player manipulation must pass through this pipeline.

Do not let individual power scripts modify GridMap cells or villagers directly.

### **4.5 Editing history**

Include:

- Undo.
- Redo.
- Operation previews.
- Confirmation for particularly large operations.
- Operation history.

Each manipulation should be recorded as a transaction containing the affected targets and their previous and new states.

This is particularly important because the player will make enormous changes to the world. Being able to undo an accidental selection is essential.

For huge operations, undo should operate at the project or transaction level, not require retaining a separate heavyweight copy of the entire world.

## **5. The block and world system**

### **5.1 World representation**

Use a three-dimensional voxel grid organised into chunks.

Proposed development configuration:

**Initial test world**

# **64 × 64 × 32**

Horizontal blocks × horizontal blocks × vertical blocks

**Chunk dimensions**

# **16 × 16 × 16**

Independent data and rendering units.

This is an initial test configuration, not a maximum playable world size.

World dimensions must be configurable.

Use chunk streaming and persistence to support larger worlds as required by hardware.

Do not implement a giant dictionary containing every world coordinate.

### **5.2 Block architecture**

Each block type has a definition.

A block definition contains:

- Unique ID.
- Display name.
- Mesh reference.
- Material.
- Tags.
- Physical properties.
- Structural properties.
- Domain interaction data.
- Optional special behaviour.

Examples of tags:

```
stone
solid
structural
flammable
organic
transparent
fluid
conductive
growable
```

Properties are assigned only when relevant.

A stone block doesn't need crop data. A tree doesn't need door-interaction data.

Store additional runtime state separately from the block definition.

### **5.3 Initial block library**

Build a useful library from the beginning.

| Category     | Initial examples                    |
| ------------ | ----------------------------------- |
| Earth        | Dirt, grass, sand, clay, mud        |
| Stone        | Rock, granite, limestone            |
| Organic      | Leaves, wood, roots, flowers        |
| Water        | Water, ice                          |
| Construction | Planks, bricks, stone bricks, walls |
| Structural   | Doors, stairs, floors               |
| Sacred       | Shrine, altar                       |
| Functional   | Storage, bed, workstation           |
| Decorative   | Lantern, statue, pottery            |

The library should expand through data definitions and mesh assets, not alterations to the underlying block engine.

### **5.4 World generation**

The initial world generator should create:

- Hills and valleys.
- Water features.
- Forests.
- Open terrain.
- Basic resource locations.
- A suitable location for the opening meteor crater.

Use deterministic seeds.

Saving and reloading a world must preserve both the original seed and all changes made by the player.

## **6. Domains and divine interaction**

Domains are not traditional RPG classes or limited ability trees.

They are different ways of manipulating the underlying systems of reality.

A domain describes what the player can influence and how that influence interacts with the world.

### **6.1 Domain architecture**

Create `DomainDefinition` Resources.

Each domain contains:

- Unique ID.
- Name.
- Description.
- Associated concepts.
- Valid target tags.
- Supported operations.
- Interaction rules.
- Available effect types.
- Mastery progression.
- Visual and audio feedback.

There must be no hard-coded maximum number of domains.

Domains should be addable through data assets and compatible interaction rules.

### **6.2 Initial demonstration domains**

Implement five to prove the system.

| Domain        | Main interactions                         |
| ------------- | ----------------------------------------- |
| Earth / Stone | Terrain, rocks, minerals, structures      |
| Water         | Water, ice, flow, flooding                |
| Flame         | Heat, combustion, material transformation |
| Storm         | Wind, pressure, lightning, weather        |
| Life / Nature | Plants, organic matter, living entities   |

These are the initial content examples, not a restriction on future domains.

Death, Light, Shadow, Mind, Chaos, Order, Space and many others should be possible later without architectural redesign.

### **6.3 Domain interaction examples**

Earth can:

- Create stone.
- Reshape rock.
- Raise terrain.
- Strengthen walls.
- Weaken geological structures.

Water can:

- Create water.
- Redirect rivers.
- Flood terrain.
- Freeze water.
- Interact with organic life.

Flame can:

- Ignite eligible blocks.
- Burn vegetation.
- Heat materials.
- Transform certain materials.
- Extinguish or purify through appropriate interactions.

Life / Nature can:

- Grow plants.
- Restore damaged vegetation.
- Heal living targets.
- Influence growth and reproduction.
- Transform eligible organic blocks.

Storm can:

- Push objects.
- Create strong winds.
- Influence weather.
- Generate lightning.
- Interact with exposed structures and targets.

### **6.4 Domain combinations**

Domains must be able to interact.

Examples:

- Water + Cold: Ice.
- Flame + Earth: Melted or transformed minerals.
- Life + Water: Accelerated plant growth.
- Storm + Water: Powerful storms and flooding.
- Flame + Storm: Lightning and ignition interactions.

Do not build a bespoke script for every possible combination.

Use shared effect definitions, target properties and interaction rules.

### **6.5 Power progression**

The player starts powerful.

Basic block manipulation is available immediately.

The progression system should expand the complexity and scale of what the player can accomplish.

Separate these attributes:

| Attribute     | Effect                                           |
| ------------- | ------------------------------------------------ |
| Mastery       | Understanding of a domain                        |
| Precision     | Selectivity and targeting accuracy               |
| Scope         | Area and volume available for operations         |
| Efficiency    | Time required for sustained operations           |
| Comprehension | Ability to discover and use complex interactions |

Do not make basic abilities randomly fail.

The player should be able to confidently place, remove and manipulate local blocks from the opening.

Progression gives access to more sophisticated effects and makes major operations more efficient.

### **6.6 Discovery**

Domain knowledge develops through experimentation.

Using a domain against new materials, entities and environmental conditions can reveal interactions.

Maintain a discovery record.

For example, a player experimenting with Flame on different rocks may discover that some materials melt or transform under sufficient heat.

This creates progression through experimentation rather than repetitive experience farming.

## **7. Global time and Great Works**

Time is a core system, but it exists to support the player's manipulation of the world, not turn the game into a historical management simulator.

There are two distinct forms of world manipulation:

**Immediate manipulation:** Change individual blocks and small areas instantly.

**Great Works:** Commit to enormous changes that require sustained divine effort and in-game time.

### **7.1 The world clock**

Create one authoritative `WorldClock`.

It tracks:

- Minutes and hours.
- Days.
- Seasons.
- Years.
- Generations.

Different systems update at different intervals.

| System                      | Update frequency              |
| --------------------------- | ----------------------------- |
| Player movement             | Physics frames                |
| Rendering                   | Render frames                 |
| Local environmental effects | Scheduled simulation ticks    |
| Villager decisions          | Scheduled decision intervals  |
| Crops and plants            | Game-time intervals           |
| Ageing                      | Daily or monthly intervals    |
| Settlement development      | Monthly or seasonal intervals |
| Civilisation development    | Yearly or event-triggered     |

The actual simulation speed must be configurable.

Recommended initial gameplay target: approximately one in-game day per 10–20 minutes of normal play. This is a starting balance target, not a fixed technical requirement.

Add:

- Pause.
- Normal speed.
- Accelerated speed.
- Meditation time acceleration.

Use a central fixed-step simulation scheduler with an accumulator. Do not make every world system run independently through hundreds of Timer nodes.

At accelerated speeds, use efficient scheduled and aggregated updates rather than attempting to replay every ordinary simulation decision.

### **7.2 Great Works**

This is the central connection between divine power and global time.

The player can perform an enormous action by selecting an area, defining the transformation and committing to the required time.

Examples:

| Operation              | Scale          | Expected treatment        |
| ---------------------- | -------------- | ------------------------- |
| Move a stone           | One block      | Immediate                 |
| Raise a hill           | Small region   | Immediate or short action |
| Create a forest        | Large region   | Sustained work            |
| Divert a river         | Regional       | Great Work                |
| Raise a mountain range | Massive        | Long Great Work           |
| Dry an ocean           | World-changing | Extreme Great Work        |

The exact time requirements are balancing values, not arbitrary hardcoded rules.

### **7.3 The Great Work system**

Each project is a persistent simulation object.

A `WorldProject` contains:

- Project ID.
- Initiating player.
- Domain.
- Operation type.
- Selected region.
- Target transformation.
- Initial world state reference.
- Total work required.
- Progress.
- Start date.
- Estimated completion date.
- Current status.
- Interruption and cancellation state.

Use a configurable work calculation:

\\[ T = \frac{V \times C \times R}{M \times A} \\]

Where:

- \\(T\\) = required in-game time.
- \\(V\\) = affected volume.
- \\(C\\) = transformation complexity.
- \\(R\\) = environmental resistance.
- \\(M\\) = relevant domain mastery.
- \\(A\\) = applicable divine anchor/support modifier.

This is a starting model. The coefficients should be tuned and tested; it should not be treated as a real-world physics formula.

### **7.4 How a Great Work behaves**

1. Player selects a region.
2. Player chooses the desired operation.
3. A preview shows the intended result.
4. The system calculates the estimated time.
5. Player starts the work.
6. The avatar enters a meditation or channeling state.
7. Time accelerates.
8. The world continues simulating.
9. The transformation is applied progressively.
10. The project completes and the player awakens.

For example, while you raise a mountain range:

- Seasons change.
- Villagers age.
- Crops grow and are harvested.
- Settlements develop.
- Weather continues.
- Political or social events can occur.
- Nearby communities may be affected by the changing terrain.

The mountain should visibly emerge over the duration of the project, not appear suddenly after a loading screen.

### **7.5 Interruption rules**

The player must be able to interrupt a Great Work.

When interrupted:

- Completed work remains.
- Uncompleted work stops.
- The project can be resumed if its conditions remain valid.
- The player can inspect its remaining work.

If something else changes the target area during the project, affected cells must be revalidated before the next work batch is applied.

This prevents a long-running project from blindly overwriting subsequent player or world changes.

### **7.6 Meditation**

Meditation is the player's deliberate decision to withdraw from direct control and allow time to pass.

It should support:

- A selected duration.
- A project completion target.
- A chosen time multiplier.
- An option to wake manually.

Crucially, there is no automatic punishment for being inactive.

You do not gradually lose your godhood, forget your domains or become mortal because you spent 200 years meditating.

Your immortality is part of the fantasy.

The cost of meditation is the passage of time and the world changing without your intervention.

### **7.7 The avatar and divine condition**

Do not give the avatar conventional RPG health, hunger, thirst, stamina or mana bars.

The player is not a survival character.

The avatar exists to provide physical presence and a way to interact with the environment.

For the core game:

- No ordinary health system.
- No hunger or thirst.
- No stamina management.
- No passive divinity depletion.
- No automatic loss of control through inactivity.
- No requirement to collect prayer to use basic powers.

Powerful environmental impacts may interrupt movement or meditation, but the player should not be constantly managing physical survival.

Later, supernatural threats can introduce meaningful risks to the divine manifestation if appropriate.

## **8. Environmental simulation**

The world must respond to manipulation without requiring a scientifically accurate simulation of every physical process.

Prioritise understandable, deterministic rules.

### **Initial environmental systems**

| System               | Initial functionality                                      |
| -------------------- | ---------------------------------------------------------- |
| Fire                 | Spreads to eligible flammable blocks, consumes fuel        |
| Water                | Occupies cells, flows downhill and fills lower spaces      |
| Ice                  | Forms under appropriate temperature conditions             |
| Plants               | Grow, spread and die according to environmental conditions |
| Weather              | Basic rain, wind, storms and temperature                   |
| Structural integrity | Buildings can be damaged, weakened and destroyed           |
| Decay                | Organic materials deteriorate over time                    |

Avoid full computational fluid dynamics, complex meteorology or realistic geological simulation.

For example, water can use a simplified cell-based flow algorithm. It should look convincing and produce predictable results without simulating millions of fluid particles.

### **Environmental simulation requirements**

1. Systems operate on scheduled simulation ticks.
2. Only affected cells and neighbouring areas are updated.
3. Each system reads world data and submits changes through the world modification interface.
4. Environmental effects can trigger secondary effects.
5. All changes must be observable and reproducible.
6. Player manipulation must be able to override natural processes.

Example:

The player ignites a forest using Flame.

- Trees burn according to their flammability.
- Fire spreads to nearby eligible vegetation.
- Fuel is consumed.
- Smoke and visual effects appear.
- Villagers respond to the fire.
- Settlement infrastructure may be damaged.
- The forest can eventually regrow.

One action affects multiple systems without requiring a specially scripted forest-destruction sequence.

## **9. Autonomous inhabitants**

Villagers exist to demonstrate that the world is alive and responds to the player's actions.

They should be individual characters, but the simulation must remain manageable for AI development.

### **9.1 Individual villager data**

Every villager has:

| Category      | Properties                             |
| ------------- | -------------------------------------- |
| Identity      | ID, name, age, appearance              |
| Physical      | Health, injuries, current location     |
| Needs         | Hunger, rest, safety, social           |
| Personality   | Traits and preferences                 |
| Skills        | Farming, building, gathering, crafting |
| Relationships | Family, friends, rivals                |
| Beliefs       | Religion and domain associations       |
| Memory        | Important witnessed events             |
| Occupation    | Profession and current task            |
| Inventory     | Carried resources and items            |

Villagers should not all behave identically.

Personality influences their reactions and choices.

Examples:

- Brave versus cowardly.
- Curious versus cautious.
- Generous versus selfish.
- Industrious versus lazy.
- Religious versus sceptical.

### **9.2 AI architecture**

Use **Utility AI with persistent action plans**.

At scheduled intervals, a villager evaluates available actions and assigns scores based on its circumstances.

Possible actions:

- Eat.
- Sleep.
- Gather resources.
- Farm.
- Build.
- Craft.
- Trade.
- Socialise.
- Seek shelter.
- Pray.
- Flee danger.
- Investigate unusual events.

The highest-scoring suitable action is selected.

A villager should retain a plan until:

- It is completed.
- Its objective becomes unavailable.
- A more important need arises.
- A significant event requires intervention.

Do not make every villager reassess every available action on every simulation tick.

### **9.3 Memory and reaction**

Memories are particularly important for divine interaction.

A villager should remember significant events such as:

- Seeing the player create a mountain.
- Having their home destroyed.
- Witnessing a resurrection.
- Being healed.
- Surviving a flood.
- Witnessing a strange divine transformation.

Emotions are derived from personality, memory and current circumstances.

The same miracle should not produce an identical response in every villager.

### **9.4 Initial village behaviours**

Implement these first:

1. Gathering food and materials.
2. Eating and resting.
3. Seeking shelter.
4. Basic farming.
5. Constructing simple homes.
6. Storing resources.
7. Maintaining relationships.
8. Responding to dangers.
9. Witnessing and remembering divine actions.

Later additions can include complex economic systems, advanced politics and competing religions.

### **9.5 Navigation**

Use grid-based A\* for the initial game.

The world is already arranged on a grid, and the first villagers only need to navigate the terrain surface.

Use a 2D navigation grid mapped onto the world's horizontal coordinates, with height and slope information attached to each walkable cell.

This is simpler than continually rebuilding 3D navigation meshes after terrain manipulation.

Godot provides `AStarGrid2D` for partial grid pathfinding.


Godot Engine (4.x) documentation in English



When the player alters terrain:

- Update affected walkability cells.
- Invalidate affected paths.
- Recalculate only when agents need a new route.

## **10. Civilisation development**

This system exists to give time and world manipulation consequences.

It must not become the main development focus.

### **10.1 Settlement information**

Each settlement tracks:

- Population.
- Food and material reserves.
- Housing.
- Production.
- Employment.
- Infrastructure.
- Safety.
- Knowledge.
- Social stability.
- Cultural tendencies.

Villagers contribute to settlement development through their work.

The settlement manager assigns shared priorities, while individuals decide how to execute their tasks.

### **10.2 Civilisation progression**

The initial game should support a curated progression:

1. **Primitive camps**

   Hunting, gathering, primitive tools and simple shelters.
2. **Early settlements**

   Agriculture, storage, permanent homes and specialised work.
3. **Developed villages**

   Crafting, construction, trade and organised communities.
4. **Towns and cities**

   Advanced infrastructure, larger institutions and established cultural identities.
5. **Low-fantasy medieval civilisation**

   Fortifications, masonry, metalworking, organised governments and larger cities.

**Technology ceiling for the core game: pre-industrial, approximately late-medieval fantasy.**

No modern technology, firearms, industrialisation or electrical infrastructure in the initial release.

This is a deliberate content boundary, not a limitation of the simulation architecture.

### **10.3 Development is conditional**

A civilisation does not automatically advance because 100 years have passed.

It requires:

- Population.
- Food surplus.
- Resources.
- Knowledge.
- Skilled labour.
- Suitable infrastructure.
- Relative stability.

Technology unlocks should be based on prerequisites and opportunities.

For example, agriculture needs suitable knowledge, available land and food-production resources.

### **10.4 Destruction and recovery**

When the player destroys something, the civilisation simulation must register the consequences.

Destroying a settlement may affect:

- Population.
- Housing.
- Knowledge.
- Infrastructure.
- Resources.
- Trade routes.
- Social stability.

Rebuilding takes time because these foundations must be restored.

Preserve continuity where possible. Survivors can carry knowledge, records can survive and neighbouring settlements can preserve inherited skills.

### **10.5 Culture**

Maintain a small number of continuously updated cultural tendencies.

For the core game:

- Harmony with nature.
- Militarisation.
- Social cohesion.
- Fear and security.
- Religious influence.

These values influence the settlement's architecture, priorities and behaviour.

They should not be treated as a fixed good/evil alignment.

A community might become militaristic because of repeated attacks, environmentally destructive because of resource pressure, or deeply nature-aligned because of its surroundings and divine influence.

The player's actions should help shape these trajectories.

### **10.6 World history**

Implement a simple World Chronicle.

It records major events:

- Settlement founded.
- Structure constructed.
- Significant divine event.
- Major destruction.
- Population displacement.
- Technological discovery.
- Settlement expansion.
- Settlement collapse.
- Religious development.

Allow important places to retain historical information.

This gives the player a way to see the long-term consequences of their actions without turning history management into another complicated subsystem.

# **PART III — TECHNICAL ARCHITECTURE**

## **11. Project structure**

Use a modular architecture, with each system having a clearly defined responsibility.

Recommended directory structure:

```
res://
│
├── AGENTS.md
├── project.godot
│
├── docs/
│   ├── GAME_DESIGN.md
│   ├── ARCHITECTURE.md
│   ├── ROADMAP.md
│   ├── SYSTEM_INTERFACES.md
│   └── DEVELOPMENT_LOG.md
│
├── core/
│   ├── game_manager.gd
│   ├── event_bus.gd
│   ├── simulation_clock.gd
│   ├── simulation_scheduler.gd
│   ├── world_registry.gd
│   └── save_manager.gd
│
├── player/
│   ├── avatar.tscn
│   ├── avatar_controller.gd
│   ├── avatar_state.gd
│   ├── avatar_appearance.gd
│   ├── camera_controller.gd
│   └── interaction_controller.gd
│
├── world/
│   ├── data/
│   │   ├── world_data.gd
│   │   ├── chunk_data.gd
│   │   ├── block_data.gd
│   │   └── world_generator.gd
│   │
│   ├── rendering/
│   │   ├── world_renderer.gd
│   │   ├── chunk_renderer.gd
│   │   └── gridmap_renderer.gd
│   │
│   ├── manipulation/
│   │   ├── target_resolver.gd
│   │   ├── selection_manager.gd
│   │   ├── brush_manager.gd
│   │   ├── world_operations.gd
│   │   ├── world_transaction.gd
│   │   └── operation_history.gd
│   │
│   ├── simulation/
│   │   ├── environment_simulation.gd
│   │   ├── fire_simulation.gd
│   │   ├── water_simulation.gd
│   │   ├── plant_simulation.gd
│   │   └── structural_simulation.gd
│   │
│   └── navigation/
│       └── world_navigation.gd
│
├── divinity/
│   ├── domain_manager.gd
│   ├── domain_definition.gd
│   ├── operation_resolver.gd
│   ├── effect_resolver.gd
│   ├── effect_definition.gd
│   ├── domain_discovery.gd
│   ├── mastery_system.gd
│   └── great_work_manager.gd
│
├── entities/
│   ├── entity_registry.gd
│   ├── entity_data.gd
│   ├── entity_renderer.gd
│   └── entity_interaction.gd
│
├── society/
│   ├── villager_data.gd
│   ├── villager_manager.gd
│   ├── villager_ai.gd
│   ├── utility_ai.gd
│   ├── action_planner.gd
│   ├── needs_system.gd
│   ├── memory_system.gd
│   ├── relationship_system.gd
│   ├── belief_system.gd
│   ├── village_manager.gd
│   └── civilisation_manager.gd
│
├── interface/
│   ├── main_hud/
│   ├── manipulation/
│   ├── domain_panel/
│   ├── inspection/
│   ├── meditation/
│   └── world_history/
│
├── resources/
│   ├── blocks/
│   ├── materials/
│   ├── domains/
│   ├── effects/
│   ├── buildings/
│   ├── items/
│   ├── villagers/
│   └── technologies/
│
├── assets/
│   ├── models/
│   ├── textures/
│   ├── materials/
│   ├── animations/
│   ├── audio/
│   └── particles/
│
└── tests/
    ├── unit/
    ├── integration/
    └── gameplay/
```

The directory structure is a target organisation. Do not create dozens of empty files just to satisfy it.

### **11.1 Data ownership**

This needs to be strict.

| System           | Owns                                             |
| ---------------- | ------------------------------------------------ |
| WorldData        | Block and chunk state                            |
| WorldRenderer    | Visual representation of the world               |
| WorldOperations  | All player and system-driven block modifications |
| DomainManager    | Domain progression and definitions               |
| EffectResolver   | Domain and target interactions                   |
| WorldClock       | Current world time                               |
| GreatWorkManager | Long-running transformations                     |
| EntityRegistry   | Entity identities and state                      |
| VillagerManager  | Individual villager simulation                   |
| VillageManager   | Settlement-level state                           |
| SaveManager      | Serialisation and restoration                    |

Use direct references or injected system interfaces for requests.

Use typed signals for notifications.

EventBus should handle broad events that multiple systems need to observe. It should not become a global communication method for everything.

### **11.2 Runtime data versus content definitions**

Use Godot Resources for definitions:

- Block types.
- Materials.
- Domains.
- Effects.
- Buildings.
- Technologies.
- Villager traits.

Use runtime data structures for changing game state:

- Current block states.
- Chunk contents.
- Villager needs.
- Active projects.
- Current world time.
- Settlement inventories.

Godot Resources are serialisable data containers and are a natural fit for reusable game definitions.


Godot Engine (stable) documentation in English



### **11.3 Simulation order**

The simulation coordinator should execute systems in a predictable order.

Recommended order:

1. Advance world clock.
2. Process active Great Works.
3. Process world manipulation requests.
4. Resolve environmental effects.
5. Update entity state.
6. Update villager needs.
7. Execute scheduled villager decisions.
8. Update settlement resources.
9. Update settlement development.
10. Record important historical events.
11. Notify rendering and interface systems of changes.

Individual systems should only update when needed.

Do not scan every block and every villager on every tick.

### **11.4 World rendering**

The initial renderer uses one GridMap per loaded chunk.

Each chunk has:

- Its own block data.
- Its own GridMap.
- Local block coordinates.
- A dirty-state flag.
- Save and load support.

When a block changes:

1. Update its block data.
2. Update its GridMap cell.
3. Update relevant neighbouring cells if necessary.
4. Update local collision if necessary.
5. Notify dependent systems.

Use repeated mesh instances for decorative objects such as grass, flowers and trees where appropriate.

If profiling eventually shows GridMap is too expensive for the required scale, replace the rendering backend with greedy meshing while preserving the same world-data and manipulation interfaces.

The simulation must never depend on which renderer is currently being used.

### **11.5 World saving**

Implement saving from the beginning, not at the end of development.

The save system must preserve:

- World generation seed.
- Modified chunks.
- Block states.
- Player position.
- Avatar appearance.
- Domain discovery and mastery.
- World clock.
- Active Great Works.
- Villager identities and states.
- Settlements.
- Important historical events.

Use:

- Readable structured metadata for debugging.
- Packed data for large block arrays.
- Chunk-level save files.
- Versioned save formats.
- Temporary files followed by safe replacement of completed saves.

Do not store the entire world as one enormous JSON document.

The save system must support upgrading older saves as the game evolves.

### **11.6 Scaling**

There must be no artificial design limit of 40 villagers or 48 × 48 blocks.

Instead, use configurable simulation and rendering budgets.

World:

- Load nearby chunks.
- Unload distant chunks where safe.
- Persist modified chunks.
- Generate additional chunks on demand.

Villagers:

- Nearby villagers receive full AI.
- Regional villagers receive reduced simulation.
- Distant settlements use aggregated simulation.

These are performance strategies, not restrictions on the game's world.

For testing, use small scenarios. For actual play, increase the world and population as performance allows.

# **PART IV — DEVELOPMENT ROADMAP**

## **12. Development principles**

Development must be incremental and testable.

Every phase produces a working build.

AI agents must not attempt to build the entire game in one operation.

The coding process should follow:

1. Read the relevant project documentation.
2. Inspect existing implementation.
3. Identify the systems involved.
4. Plan the smallest complete implementation.
5. Implement the feature.
6. Test it.
7. Run the game when visual verification is relevant.
8. Check for regressions.
9. Update documentation.
10. Commit the changes.

Do not advance into the next phase merely because source files exist. The current phase must meet its acceptance criteria.

## **Phase 0 — Project foundation**

First development milestone

**Goal:** Create the project, establish conventions and prove the chosen technical foundation.

### **Build**

1. Godot 4.8 project.
2. Git repository.
3. Folder structure.
4. AGENTS.md.
5. Project documentation.
6. Typed GDScript conventions.
7. Basic main scene.
8. Initial test harness.
9. World clock prototype.
10. Save/load prototype.

### **Technical experiments**

Before committing to the full architecture, build small proofs of concept:

- One GridMap containing several block types.
- One chunk containing a 3D block grid.
- One block being removed and replaced through code.
- Mouse raycasting against a block.
- Orthographic isometric camera.
- Saving and reloading chunk data.

These are the highest-risk technical assumptions. Validate them before building on top.

### **Acceptance criteria**

- Project launches without errors.
- Git is configured.
- Automated tests can run headlessly.
- One chunk can be generated.
- Blocks can be modified through simulation data.
- Modified blocks render correctly.
- Chunk data can be saved and restored.
- The project has documented technical conventions.

Do not begin complex villagers or domain development here.

## **Phase 1 — Isometric avatar and first world**

**Goal:** Create the basic game experience.

### **Build**

1. Main game scene.
2. Low-poly humanoid avatar.
3. Basic character movement.
4. Orthographic isometric camera.
5. Smooth camera follow.
6. Camera zoom.
7. Fixed camera orientation.
8. Mouse raycasting.
9. Hovered-block highlighting.
10. Basic interaction interface.
11. Initial terrain and crater.

The avatar begins naked and without an established identity.

The opening can use a simple starfall introduction followed by the player awakening beside the divine anchor.

### **Acceptance criteria**

- Player can move smoothly.
- Camera follows correctly.
- Player remains visible.
- World blocks can be targeted.
- Hover and selection visuals work.
- The crater can be explored.
- Scene works at the intended camera zoom levels.

## **Phase 2 — The editable block world**

**Goal:** Create the foundation for all world manipulation.

### **Build**

1. Block definitions.
2. Chunk data.
3. World data manager.
4. GridMap chunk renderer.
5. Chunk generation.
6. Procedural terrain generation.
7. Chunk loading and unloading.
8. Block placement.
9. Block removal.
10. Block replacement.
11. Terrain elevation data.
12. World saving.
13. World loading.

Initial block library: approximately 20–30 blocks.

These should cover different materials and functions rather than being 30 visually identical variations.

### **Acceptance criteria**

- Multiple chunks can be created.
- World dimensions are configurable.
- Blocks can be individually modified.
- Rendering updates after modifications.
- Terrain changes create appropriate collision updates.
- Chunk boundaries work correctly.
- Save/load preserves world modifications.
- Block definitions can be added without changing the world manager.

## **Phase 3 — Universal divine manipulation**

**Goal:** Make the player feel like they have direct control over the world's building blocks.

### **Build**

1. World targeting system.
2. Single-block selection.
3. Brush selection.
4. Box selection.
5. Operation selection.
6. Create operation.
7. Destroy operation.
8. Replace operation.
9. Move operation.
10. Copy operation.
11. Raise/lower terrain.
12. Area preview.
13. Batch modifications.
14. Transaction system.
15. Undo/redo history.

The player should now have meaningful control over the world without needing the domain system to function.

### **Acceptance criteria**

- Individual blocks can be manipulated.
- Multiple blocks can be manipulated together.
- Brushes work predictably.
- Selected regions show a preview.
- Operations are applied through one shared interface.
- Invalid operations are rejected safely.
- Ordinary operations can be undone and redone.
- Large operations do not freeze rendering.

**Important milestone:** At the end of this phase, the game should already be a rudimentary isometric world-editing god game.

## **Phase 4 — Domains and divine effects**

**Goal:** Add the domain framework that extends the player's manipulation abilities.

### **Build**

1. DomainDefinition Resources.
2. EffectDefinition Resources.
3. Domain manager.
4. Target compatibility system.
5. Domain interaction resolver.
6. Shared effect pipeline.
7. Effect parameters.
8. Secondary effects.
9. Domain discovery.
10. Mastery progression.
11. Domain visual feedback.

### **Initial content**

Implement the five demonstration domains:

- Earth.
- Water.
- Flame.
- Storm.
- Life/Nature.

Give each domain multiple interactions with different target types.

### **Example acceptance tests**

- Earth creates and transforms geological blocks.
- Water creates and changes water blocks.
- Flame ignites eligible materials.
- Storm applies physical forces and weather effects.
- Life changes organic blocks and affects living entities.
- A domain can interact with another domain's previous effects.
- A new domain can be introduced through content definitions without rewriting the core manipulation system.

## **Phase 5 — Global time and Great Works**

**Goal:** Connect divine action to the passage of time.

### **Build**

1. WorldClock.
2. Calendar interface.
3. Time scaling.
4. Simulation scheduler.
5. Meditation interface.
6. WorldProject data structure.
7. GreatWorkManager.
8. Project duration calculation.
9. Progressive world transformation.
10. Project interruption.
11. Project resumption.
12. Project persistence.
13. Completion notifications.

### **Test scenarios**

**Scenario A:** Create a forest in an area that can be transformed immediately.

**Scenario B:** Raise an enormous hill through a longer project.

**Scenario C:** Start a major terrain transformation and meditate for several in-game years.

**Scenario D:** Interrupt a project halfway through and resume it later.

**Scenario E:** Change a target area while a Great Work is running and verify that the system handles conflicts correctly.

### **Acceptance criteria**

- World time advances independently of rendering.
- Time controls work.
- Meditation advances the entire simulation.
- Great Works take configurable in-game time.
- Large transformations happen progressively.
- Projects can be saved and resumed.
- Interruptions do not corrupt world data.
- The player does not lose domain mastery merely by meditating.

## **Phase 6 — Environmental systems**

**Goal:** Make the manipulated world physically and environmentally responsive.

### **Build**

1. Fire simulation.
2. Water flow.
3. Basic temperature.
4. Freezing and thawing.
5. Plant growth.
6. Weather conditions.
7. Structural damage.
8. Material decay.
9. Environmental effect propagation.

### **Acceptance criteria**

- Fire interacts with block properties.
- Water flows according to terrain.
- Plants respond to environmental conditions.
- Environmental processes update only affected regions.
- Player manipulation can initiate, alter and stop environmental processes.
- Environmental interactions are deterministic and testable.

## **Phase 7 — Villagers and autonomous activity**

**Goal:** Populate the world with autonomous individuals.

### **Build**

1. Villager data.
2. Villager scenes and visuals.
3. Basic navigation.
4. Individual identity.
5. Needs.
6. Personality.
7. Utility AI.
8. Persistent action planning.
9. Food gathering.
10. Eating and resting.
11. Basic social interactions.
12. Memory.
13. Emotional reactions.
14. Divine event witnessing.

Start with roughly 8–12 villagers in the first test settlement.

This is a convenient initial test population, not a hard-coded gameplay maximum.

### **Acceptance criteria**

- Villagers act autonomously.
- Villagers can meet their basic needs.
- Personalities affect decisions.
- Villagers remember significant events.
- They react to the player's manipulation.
- They recover from interrupted actions.
- Villager navigation responds correctly to terrain changes.
- Simulation decisions are independently testable.

## **Phase 8 — Villages and civilisation**

**Goal:** Give the world the ability to develop independently.

### **Build**

1. Village manager.
2. Shared resource inventories.
3. Profession system.
4. Farming.
5. Basic crafting.
6. Construction blueprints.
7. Autonomous building.
8. Family relationships.
9. Settlement population tracking.
10. Basic beliefs and worship.
11. Settlement development.
12. Limited technology progression.
13. Cultural tendencies.
14. Historical event recording.
15. World Chronicle.

### **Acceptance criteria**

- Villagers can gather and store resources.
- Villagers can produce food.
- Villagers can construct basic buildings.
- Settlements react to shortages.
- Settlements can expand over time.
- Technology progression depends on conditions, not simply elapsed years.
- Destruction has lasting consequences.
- Settlements can recover.
- The Chronicle records major events.

## **Phase 9 — Scaling, persistence and complete playable loop**

**Goal:** Turn the connected systems into a reliable game.

### **Build**

1. Chunk streaming.
2. Persistent modified-world storage.
3. Simulation LOD.
4. Regional settlement simulation.
5. Population promotion and demotion.
6. Performance profiling.
7. Save versioning.
8. World history interface.
9. Improved manipulation interface.
10. Domain mastery interface.
11. Visual and audio polish.
12. Tutorial and opening sequence.
13. Gameplay balancing.
14. Regression tests.

### **Acceptance criteria**

- Large worlds can be explored and saved.
- The player can manipulate the world at different scales.
- Great Works advance while the world simulates.
- Villagers respond to manipulation.
- Civilisations evolve while the player is absent.
- The player can return after extended meditation and observe changes.
- Saves preserve world, entity, domain and project state.
- The game has a complete, enjoyable gameplay loop.

## **13. Definition of the first complete game**

The first release does not need every possible domain or civilisation feature.

It must deliver this experience:

## **First complete gameplay loop**

1. **Awaken**

   Arrive in the world as an unknown divine being.
2. **Explore**

   Travel through the isometric landscape and inspect its building blocks.
3. **Manipulate**

   Create, destroy, move and transform the world directly.
4. **Discover**

   Experiment with domains and discover different interactions.
5. **Influence**

   Affect the environment and the inhabitants of the world.
6. **Undertake Great Works**

   Commit to large-scale transformations that take time.
7. **Observe**

   See how the world and its people respond, adapt and evolve.
8. **Return**

   Resume control of the world and continue shaping it.

This is the target experience. Everything else should support it.

# **PART V — AI DEVELOPMENT RULES**

## **14. AGENTS.md**

This file belongs in the root of the project.

It is the coding agent's permanent instruction set. Keep it focused on rules that must apply to every implementation task.

```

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

```

## **15. AI agent development workflow**

I recommend maintaining a separate task file for each phase.

Example:

```
docs/
├── GAME_DESIGN.md
├── ARCHITECTURE.md
├── ROADMAP.md
├── SYSTEM_INTERFACES.md
└── tasks/
    ├── phase_00.md
    ├── phase_01.md
    ├── phase_02.md
    ├── phase_03.md
    └── ...
```

Do not ask the AI:

"Build phase 3."

Instead, give it a specific implementation task:

```
Read AGENTS.md and all relevant architecture documents.

We are currently developing Phase 3.

Task:
Implement single-block selection and highlighting.

Requirements:
- Use the existing world data system.
- Use mouse raycasting.
- Resolve the world coordinate into a block coordinate.
- Display a selection outline.
- Do not modify world data during selection.
- Keep selection logic separate from rendering.

Acceptance criteria:
- Blocks can be selected.
- Selection follows the mouse correctly.
- Empty space does not produce invalid selections.
- Selection works across chunk boundaries.
- Tests cover coordinate conversion and selection.
- The game launches without errors.

Do not implement additional manipulation operations.

Inspect the existing architecture before making changes.
Run relevant tests and report the results.
```

This approach is particularly useful for AI development because it reduces the likelihood of agents changing unrelated systems to complete a seemingly simple task.

OpenAI's Codex development guidance also recommends repository-level instructions, written plans, phase-specific tasks and reviewable changes.





### **15.1 Testing strategy**

Use three types of testing:

| Test              | Purpose                                  |
| ----------------- | ---------------------------------------- |
| Unit tests        | Verify individual calculations and rules |
| Integration tests | Verify that systems interact correctly   |
| Gameplay tests    | Verify actual player-facing behaviour    |

Examples:

**World manipulation integration test**

- Select a region.
- Replace all eligible grass blocks with stone.
- Verify the underlying world data.
- Verify that rendering updates.
- Verify that undo restores the original blocks.

**Domain integration test**

- Select a wooden block.
- Apply Flame.
- Verify that the block becomes ignited.
- Advance world time.
- Verify that fire behaves according to fuel and neighbouring material.

**Great Work integration test**

- Start a mountain-raising project.
- Advance the clock.
- Verify progressive terrain changes.
- Save the game.
- Reload the game.
- Verify that project progress and world changes are preserved.

**Civilisation integration test**

- Destroy part of a village.
- Verify that housing and population conditions change.
- Advance time.
- Verify that surviving villagers attempt to recover.

GdUnit4 is a suitable Godot testing framework. Its v7 development supports Godot 4.8 development builds; pin a compatible release and verify it against the project's exact engine version before adopting it.





# **PART VI — FUTURE EXPANSION AMENDMENTS**

These features should not be included in the initial development scope. The architecture should avoid blocking them, but they must not delay the core game.

## **Amendment A — Expanded domains**

Possible future domains:

- Death.
- Light.
- Shadow.
- Mind.
- Dreams.
- Order.
- Chaos.
- Time.
- Space.
- Gravity.
- Sound.
- Fate.
- Soul.
- Decay.
- Craft.

These should reuse the existing domain and effect systems.

## **Amendment B — Expanded civilisations**

Potential additions:

- Complex religions and competing doctrines.
- Political factions.
- Kings and dynasties.
- Wars and alliances.
- Trade networks.
- Migration.
- Cultural traditions.
- Advanced technology.
- Nature-aligned solarpunk societies.
- Dark fantasy societies.
- Highly developed cities.

The technological ceiling can eventually be reconsidered, but the initial game's pre-industrial setting should remain deliberate.

## **Amendment C — Other supernatural entities**

Potential additions:

- Monsters.
- Magical beasts.
- Spirits.
- Elementals.
- Undead.
- Demigods.
- Heroes.
- Divine champions.

They should use the existing entity, domain and effect systems where practical.

## **Amendment D — Other gods**

Potentially one of the largest future expansions.

Other gods could:

- Have their own domains.
- Influence settlements.
- Receive worship.
- Compete for territory and followers.
- Manipulate the world.
- Develop divine alliances.
- Fight over the direction of civilisation.

This is not required for the initial game.

## **Amendment E — Advanced divine manipulation**

Further abilities might include:

- Large-scale biological evolution.
- Manipulating gravity.
- Creating new life forms.
- Changing fundamental environmental rules.
- Creating entire biomes.
- Manipulating time within selected regions.
- Changing spatial relationships.
- Creating pocket dimensions.
- Rewriting fundamental material behaviour.

The generic manipulation and effect architecture should make these additions possible without rewriting the basic world system.

## **Amendment F — Advanced world simulation**

Potential future systems:

- Complex animal ecosystems.
- Predator and prey relationships.
- Disease.
- Advanced weather.
- Geological activity.
- Resource depletion.
- Complex economies.
- Detailed historical simulation.
- Procedural mythology.
- Generational cultural traditions.

## **Amendment G — Scenario and mod support**

Once the core game works:

- Custom world seeds and scenarios.
- User-created domains.
- Custom blocks and materials.
- Custom buildings.
- Custom civilisation settings.
- Mod support.
- Community-created content.

This would be particularly valuable for a sandbox god game.

# **PART VII — FINAL PROJECT SUMMARY**

## **16. What we are actually building**

[Deisim | Deku Deals](https://images.openai.com/static-rsc-4/4utGafBpG5FZJiJcJcb_yzqnpxbg9KwwySKjoikKkMK7cNW2chKFdAUaC4NPQZA35jQLFm7k4Ezbir5ijS9xtAixTGVBTSqIw4TMMvv4p1vVPoItTrHiLTbWJ7BEuOXXteEA2DAiQKksQEJJKFWHnKgBOaQmNGoLEYI5OQjXT28?purpose=inline)

[Godus is deadus: Peter Molyneux's controversial Godus games are finally being taken off Steam | PC Gamer](https://images.openai.com/static-rsc-4/3_4hPeKG5uj7y9_gDGTx6EvzhoASntl7301Dw2gSuP3VoBaGaX4EQV32okntBJ5J1iJK0QDVaB-RHBzia3LY1ti8h5LyTUc8v9imMg_-ONMIca8No_cxRjwzPr-n5Xu8LHGYO6TBHFj1oQmczXh7u8aEXSV6W0o2aK70BlCtikg?purpose=inline)

[Blend Swap | BLENDER Timelapse: Low poly isometric work!](https://images.openai.com/static-rsc-4/u0BvPHAxtLIYnFM67741_K_J-l8NqeDpgxAIEldQ6vPWfHjE2KYfIBQs3j_Z7hC2Jvhky4aLU38WxHHhl5hUX84eCEOTh5L8FhQdnNIF3nhNmw0SPK873Cc9knJ_ojtTEtCvRTb7_qySwwBtIY--2ng75eyW96v5f3tNDMPdfeE?purpose=inline)


The game's hierarchy of importance is:

## **Primary gameplay**

**1. Direct world manipulation**

Blocks, materials, terrain, structures and environmental forces.

**2. Domains and divine effects**

Expand what the player can do with the world.

**3. Large-scale divine works**

Transformations that require meditation and world time.

**4. Living world**

Villagers, settlements, environmental reactions and civilisation development.

**5. History and progression**

Discovery, domain mastery, world history and long-term consequences.

The civilisation simulation should never consume development resources at the expense of the core world manipulation.

The block system, manipulation pipeline, domain engine and time system are the foundations. The other systems build on them.

## **17. Condensed development roadmap**

| Phase | Deliverable                                |
| ----- | ------------------------------------------ |
| 0     | Project architecture and technical proofs  |
| 1     | Isometric avatar and starter world         |
| 2     | Editable chunk-based block world           |
| 3     | Universal world manipulation               |
| 4     | Domain and effect engine                   |
| 5     | Global time, meditation and Great Works    |
| 6     | Environmental simulation                   |
| 7     | Autonomous villagers                       |
| 8     | Civilisations and world history            |
| 9     | Scaling, saving and complete playable game |

### **My final recommendations**

Three things I would be particularly stubborn about:

**First:** Never let the AI turn the domain system into a collection of disconnected spells. Everything should operate through the same underlying manipulation and effect systems.

**Second:** Don't sacrifice the actual game to build an elaborate civilisation simulator. The player must always be the main event.

**Third:** Get block manipulation working as early as possible. A beautiful domain system is pointless if changing the terrain feels clumsy.

The first genuinely important milestone is not a thriving village or a mountain-raising cinematic.

It is this:

You move your little avatar through a low-poly world, point at a block, change it, drag across a region and reshape the landscape. It feels immediate, satisfying and powerful.

Everything else grows from there.

## **TL;DR — The actual plan**

You're building an **isometric, low-poly, 3D god game**.

- **Camera:** Fixed orthographic isometric, avatar visible, WASD movement.
- **World:** Fully editable, chunk-based 3D blocks.
- **Core gameplay:** Create, destroy, move, copy, replace and reshape blocks and terrain.
- **Domains:** Expand the ways you can manipulate the world, without class restrictions.
- **Power:** Start powerful. No mana, hunger or conventional survival mechanics.
- **Large miracles:** Require meditation and in-game time. The world keeps evolving while you work.
- **Villagers:** Autonomous people who react to your actions and develop settlements.
- **Civilisations:** Evolve through circumstances and available technology, not a simple timer.
- **Technology:** Pre-industrial, late-medieval fantasy ceiling for the initial game.
- **Development:** Godot 4.8, typed GDScript, AI-built in nine verified phases.
- **Future:** Other gods, monsters, advanced domains, mythologies and deeper civilisation simulation.

**The central experience: Walk through the world and rewrite it, one block or one mountain range at a time.**
