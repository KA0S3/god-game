# Adding content in Godot

Open `scenes/world.tscn` and select **TheUnremembered** in the Scene dock. **Catalog** and **Domains** point to the content Resources used by the runtime. The same node exposes **World Seed**, **Scenario Bounds** and **Render Radius**.

## Add a block

1. Expand **Catalog → Blocks** on the scene root. Add a **BlockDefinition** to the array or duplicate an existing entry and choose **Make Unique**.
2. Assign an unused positive **Id**, a **Title** and a **Color**. The initial catalog uses IDs 1–15. Keep existing IDs stable because saves reference them.
3. Set **Solid** for avatar collision and **Opaque** if the block should hide covered neighbours. Add **Tags** for domain rules.
4. Leave **Mesh** empty for a tinted cube. For a custom solid mesh, set **Collision** if the default unit cube does not fit. The renderer centres each mesh in its cell.
5. Save the catalog resource, run the game, select **Create** and check the material in the list. Confirm placement, undo and save/load.

## Add a domain interaction

1. Expand **Domains** on the scene root. Add a new **DomainDefinition** with a unique **Id** and a **Title**, or expand one of the four existing domains.
2. Add an **EffectDefinition** to **Effects**. Set **Title**, **Target Tag** and **Result Block**. For example, a rule can target `mineral` and turn it into basalt (ID 11).
3. Save Resources and the scene, then choose **Infuse** in the game. Aim at a matching block and try the rule at point and brush scales.

These Resources cover tag-driven block transformations. Stateful effects such as scheduled plant growth need a simulation owner and saved runtime state.

## Change the test basin

- Set **World Seed** to try a fresh baseline. The scripted crater and river course stay recognisable while local terrain and tree placement vary.
- Set **Scenario Bounds** to change the editable volume. Keep whole-block coordinates. Load only saves with matching bounds.
- Set **Render Radius** to tune the number of loaded chunk columns around the player. Increase the radius in small steps and watch the frame rate while crossing a chunk seam.
- Changes to the seed apply to a new session. Loading an existing save restores its saved seed.
