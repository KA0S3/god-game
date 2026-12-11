extends SceneTree

const CATALOG: BlockCatalog = preload("res://content/blocks/catalog.tres")
const SCENE := preload("res://scenes/world.tscn")

var _checks := 0
var _failures := 0

func _initialize() -> void:
	create_timer(20.0).timeout.connect(func() -> void:
		push_error("Foundation suite exceeded its time budget.")
		quit(2))
	call_deferred("_run")

func _run() -> void:
	CATALOG.setup()
	_test_chunks_and_picking()
	_test_operations()
	_test_clock_and_save()
	_test_plant_growth()
	await _test_game()
	print("%d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)

func _test_chunks_and_picking() -> void:
	var data := WorldData.new(1234)
	var duplicate := WorldData.new(1234)
	_check(WorldData.chunk_of(Vector3i(-1, -16, -17)) == Vector3i(-1, -1, -2), "Negative chunk coordinates")
	for point in [Vector3i.ZERO, Vector3i(15, 15, 15), Vector3i(7, 3, 2)]:
		_check(WorldData.local_cell(WorldData.local_index(point)) == point, "Local packing round trip")
	var surface := data.top_solid(-1, 0, CATALOG)
	var across := Vector3i(-1, surface, 0)
	_check(data.block_at(across) == duplicate.block_at(across), "Seed regenerates the same chunk")
	_check(data.block_at(Vector3i(-33, 2, 0)) == BlockCatalog.AIR, "Outside scenario returns air")
	var hit := BlockPicker.cast(data, Vector3(-0.5, 30, 0.5), Vector3.DOWN, 80)
	_check(hit != null and hit.cell == across and hit.normal == Vector3i.UP, "Vertical ray selects the correct negative cell")
	var end := Vector3(across) + Vector3(0.5, 0.98, 0.5)
	var diagonal := Vector3(1, 4, 1)
	var oblique := BlockPicker.cast(data, end + diagonal, -diagonal, 10)
	_check(oblique != null and oblique.cell == across, "Oblique ray crosses fractional directions")
	_check(BlockPicker.cast(data, Vector3(100, 30, 0), Vector3.UP, 40) == null, "An empty ray returns no hit")
	var box := BlockSelection.resolve(BlockSelection.Shape.BOX, Vector3i(-1, 19, 0), Vector3i(1, 20, 1), 1, 1)
	_check(box.size() == 12 and box.has(Vector3i.ZERO + Vector3i.UP * 19), "Box resolves across chunk and layers")
	_check(BlockSelection.resolve(BlockSelection.Shape.BRUSH, Vector3i.ZERO, Vector3i.ZERO, 1, 2).size() == 10, "Brush radius and depth")
	_check(BlockSelection.resolve(BlockSelection.Shape.BOX, Vector3i.ZERO, Vector3i(100, 100, 100), 1, 1).is_empty(), "Oversize box is bounded")

func _test_operations() -> void:
	var data := WorldData.new(1234)
	var ops := WorldOperations.new(data, CATALOG)
	var a := Vector3i(-1, 19, 0)
	var b := Vector3i(0, 19, 0)
	var c := Vector3i(1, 19, 0)
	var start := ops.plan(WorldOperations.Verb.CREATE, [a, b], BlockCatalog.WOOD)
	_check(ops.apply(start).is_empty() and data.block_at(a) == BlockCatalog.WOOD, "Create across a chunk seam")
	var obstructed := ops.plan(WorldOperations.Verb.COPY, [a, b], 0, Vector3i.RIGHT)
	_check(not obstructed.error.is_empty() and data.block_at(c) == BlockCatalog.AIR, "Overlapping copy does not partially mutate terrain")
	var move := ops.plan(WorldOperations.Verb.MOVE, [a, b], 0, Vector3i.RIGHT)
	_check(ops.apply(move).is_empty() and data.block_at(a) == 0 and data.block_at(b) == BlockCatalog.WOOD and data.block_at(c) == BlockCatalog.WOOD, "Overlapping move stages all sources")
	_check(ops.undo().is_empty() and data.block_at(a) == BlockCatalog.WOOD and data.block_at(c) == 0, "Undo restores a multi-chunk transaction")
	_check(ops.redo().is_empty() and data.block_at(a) == 0 and data.block_at(c) == BlockCatalog.WOOD, "Redo replays a multi-chunk transaction")
	var copy := ops.plan(WorldOperations.Verb.COPY, [b], 0, Vector3i.UP)
	var replacement := ops.plan(WorldOperations.Verb.REPLACE, [b], BlockCatalog.STONE)
	ops.apply(replacement)
	_check(not ops.apply(copy).is_empty() and data.block_at(b + Vector3i.UP) == 0, "Copy revalidates its source at application")
	var definition: DomainDefinition = load("res://content/domains/flame.tres")
	var infuse := ops.plan(WorldOperations.Verb.INFUSE, [b, c], 0, Vector3i.ZERO, definition.effects[0])
	_check(infuse.after.size() == 1 and ops.apply(infuse).is_empty() and data.block_at(c) == 14, "A domain rule filters by material and uses a transaction")
	var tall := Vector3i(10, 20, 10)
	var top := data.top_solid(tall.x, tall.z, CATALOG)
	var lift := ops.plan(WorldOperations.Verb.RAISE, [tall, tall + Vector3i.UP], BlockCatalog.STONE)
	_check(lift.after.size() == 1 and ops.apply(lift).is_empty() and data.top_solid(tall.x, tall.z, CATALOG) == top + 1, "Raise resolves once per column")
	var lower := ops.plan(WorldOperations.Verb.LOWER, [tall], 0)
	_check(ops.apply(lower).is_empty() and data.top_solid(tall.x, tall.z, CATALOG) == top, "Lower removes the exposed terrain layer")
	ops.occupies_avatar = func(cell: Vector3i) -> bool: return cell == a
	_check(not ops.plan(WorldOperations.Verb.CREATE, [a], BlockCatalog.WOOD).error.is_empty(), "A solid edit cannot intersect the avatar")
	data.evict_baseline(WorldData.chunk_of(c))
	_check(data.block_at(c) == 14, "Modified blocks survive baseline eviction")

func _test_clock_and_save() -> void:
	var data := WorldData.new(1234)
	var ops := WorldOperations.new(data, CATALOG)
	var clock := WorldClock.new()
	var plan := ops.plan(WorldOperations.Verb.CREATE,
		BlockSelection.resolve(BlockSelection.Shape.BOX, Vector3i(-9, 20, -5), Vector3i(9, 20, 5), 1, 1),
		BlockCatalog.BRICK)
	_check(plan.error.is_empty() and plan.after.size() > WorldOperations.IMMEDIATE_LIMIT, "Large edit resolves through the same planner")
	var work := GreatWork.new(plan)
	clock.tick.connect(func(_minute: int) -> void: work.advance(ops))
	clock.advance(0.625)
	_check(work.cursor > 0 and work.cursor < work.cells.size(), "Great Work makes incremental progress on simulation time")
	clock.speed = 0
	var earlier := work.cursor
	clock.advance(30.0)
	_check(work.cursor == earlier, "Pausing the clock halts projects")
	clock.speed = 1
	work.status = "paused"
	clock.advance(0.625)
	_check(work.cursor == earlier, "A paused project leaves world time running")
	var position := Vector3(7.5, 8.5, -0.5)
	var slot := "user://foundation-%d.dat" % OS.get_process_id()
	_check(WorldSave.write(data, position, clock, work, slot) == OK, "Save writes the world and interrupted project")
	var saved := WorldSave.load_slot(CATALOG, data.bounds, slot)
	_check(not saved.is_empty(), "Load decodes the saved world")
	if saved.is_empty():
		_remove_slot(slot)
		return
	var loaded: WorldData = saved.world
	var restored: GreatWork = saved.work
	_check(saved.position == position and saved.minute == clock.minute and loaded.terrain.seed == 1234, "Seed, avatar and time survive reload")
	_check(loaded.snapshot_edits() == data.snapshot_edits() and restored.cursor == earlier and restored.status == "paused", "Chunk edits and project cursor survive reload")
	var loaded_ops := WorldOperations.new(loaded, CATALOG)
	var conflict := restored.cells[restored.cursor]
	loaded_ops.apply(loaded_ops.plan(WorldOperations.Verb.CREATE, [conflict], BlockCatalog.STONE))
	restored.status = "running"
	for step in restored.duration:
		restored.advance(loaded_ops)
	_check(restored.status == "complete" and restored.conflicts == 1 and loaded.block_at(conflict) == BlockCatalog.STONE, "Resumed work skips a changed destination")
	_check(loaded_ops.undo().is_empty() and loaded.block_at(conflict) == BlockCatalog.STONE and loaded.block_at(restored.cells[0]) == 0, "Undo reverses only the work's applied cells")
	_check(WorldSave.write(loaded, position, clock, restored, slot) == OK, "Second save rotates a backup")
	_check(WorldSave.write(data, position, clock, work, slot) == OK, "Third save safely replaces an existing backup")
	var bad := FileAccess.open(slot, FileAccess.WRITE)
	if bad != null:
		var damaged := PackedByteArray()
		damaged.resize(128)
		bad.store_buffer(damaged)
		bad.close()
	var recovered := WorldSave.load_slot(CATALOG, data.bounds, slot)
	_check(not recovered.is_empty() and recovered.recovered and recovered.work.status == "complete", "A damaged primary recovers the previous valid save")
	_remove_slot(slot)

func _test_game() -> void:
	var game := SCENE.instantiate()
	var bonus := DomainDefinition.new()
	bonus.id = &"test_domain"
	bonus.title = "Test domain"
	var rule := EffectDefinition.new()
	rule.title = "Test transmutation"
	rule.target_tag = "mineral"
	rule.result_block = BlockCatalog.SAND
	bonus.effects = [rule]
	game.domains = game.domains.duplicate()
	game.domains.append(bonus)
	root.add_child(game)
	current_scene = game
	for frame in 12:
		await physics_frame
	var data: WorldData = game.world
	var map: ChunkRenderer = game.renderer
	var camera: Camera3D = game.camera
	var avatar: DivineAvatar = game.avatar
	_check(game.hud._effects.has(rule), "Inspector-configured domains appear in the editor HUD")
	_check(camera.projection == Camera3D.PROJECTION_ORTHOGONAL and avatar.is_on_floor(), "Main scene boots with avatar on terrain and an orthographic camera")
	var avatar_start := avatar.position
	Input.action_press("walk_right")
	for frame in 30:
		await physics_frame
	Input.action_release("walk_right")
	_check(avatar.position.distance_to(avatar_start) > 0.8, "Player movement passes through the scene's normal physics controller")
	var point := Vector3i(StarterTerrain.CRATER.x, data.terrain.elevation(4, -4) + 1, StarterTerrain.CRATER.y)
	_check(map.rendered_item(point) == BlockCatalog.ANCHOR, "GridMap presents the crater anchor")
	var from := Vector3(point) + Vector3(0.5, 4, 0.5)
	var to := Vector3(point) + Vector3(0.5, 0.5, 0.5)
	var query := PhysicsRayQueryParameters3D.create(from, to, ChunkRenderer.TERRAIN_LAYER)
	_check(not game.get_world_3d().direct_space_state.intersect_ray(query).is_empty(), "GridMap collision works through physics raycasts")
	var cursor := camera.unproject_position(Vector3(point) + Vector3(0.5, 0.96, 0.5))
	game.hud.select_verb(WorldOperations.Verb.DESTROY)
	game.editor.click(cursor, true)
	_check(data.block_at(point) == BlockCatalog.AIR and map.rendered_item(point) == GridMap.INVALID_CELL_ITEM, "On-screen targeting and click update world and GridMap")
	_check(game.operations.undo().is_empty() and map.rendered_item(point) == BlockCatalog.ANCHOR, "Undo updates the running renderer")
	var plan: BlockTransaction = game.operations.plan(WorldOperations.Verb.CREATE,
		BlockSelection.resolve(BlockSelection.Shape.BOX, Vector3i(-7, 19, -5), Vector3i(7, 19, 5), 1, 1),
		BlockCatalog.PLANKS)
	game.editor.edit_requested.emit(plan)
	_check(game.pending == plan and game.editor.proposal == plan and game.work == null, "Large edits retain a preview and wait for confirmation")
	game.hud.action_requested.emit(&"confirm")
	_check(game.work.status == "running" and game.avatar.meditating and game.clock.speed == game.MEDITATION_SPEED, "Confirmation starts meditation and increases time speed")
	game.clock.advance(0.625 * 5 / game.MEDITATION_SPEED)
	game.hud.action_requested.emit(&"meditate")
	_check(game.work.status == "paused" and game.work.cursor > 0 and not game.avatar.meditating, "Waking pauses a partially completed work")
	var work_cursor: int = game.work.cursor
	game.avatar.flight = true
	game.avatar.position.y = game.world.bounds.end.y + 4.0
	var aerial: Vector3 = game.avatar.position
	game.save_slot = "user://scene-foundation-%d.dat" % OS.get_process_id()
	game.hud.action_requested.emit(&"save")
	game.hud.action_requested.emit(&"load")
	_check(game.work.status == "paused" and game.work.cursor == work_cursor, "The game UI saves and restores project progress")
	_check(game.avatar.flight and game.avatar.position.is_equal_approx(aerial), "The game restores flight and a safe aerial position")
	_remove_slot(game.save_slot)
	map.focus(Vector3i(27, 5, 27), 0)
	_check(not map.is_loaded(point), "Distance focus unloads a chunk")
	map.focus(point, 0)
	_check(map.rendered_item(point) == BlockCatalog.ANCHOR, "Refocusing reloads chunk content")
	current_scene = null
	game.queue_free()
	await process_frame

func _test_plant_growth() -> void:
	var data := WorldData.new(1234)
	var ops := WorldOperations.new(data, CATALOG)
	var clock := WorldClock.new()
	var plants := PlantGrowth.new()
	plants.configure(ops, clock)
	var soil := Vector3i(-1, 16, 0)
	var soil_two := Vector3i(2, 16, 0)
	ops.apply(ops.plan(WorldOperations.Verb.CREATE, [soil, soil_two], BlockCatalog.DIRT))
	var life: DomainDefinition = load("res://content/domains/life.tres")
	ops.apply(ops.plan(WorldOperations.Verb.INFUSE, [soil, soil_two], 0, Vector3i.ZERO, life.effects[1]))
	var due: int = plants.snapshot()[soil]
	_check(due > clock.minute and plants.snapshot().size() == 2, "Life seeding schedules deterministic growth")
	ops.apply(ops.plan(WorldOperations.Verb.DESTROY, [soil_two], 0))
	plants.advance(due - 1)
	_check(data.block_at(soil + Vector3i.UP) == 0 and plants.snapshot().size() == 1, "Growth waits for its due minute and removed seeds are cancelled")
	var slot := "user://plant-foundation-%d.dat" % OS.get_process_id()
	var saved_ok := WorldSave.write(data, Vector3.ZERO, clock, null, slot, plants.snapshot()) == OK
	var loaded := WorldSave.load_slot(CATALOG, data.bounds, slot)
	_check(saved_ok and not loaded.is_empty() and loaded.plants == plants.snapshot(), "Plant schedule survives saving")
	if not loaded.is_empty():
		var resumed := PlantGrowth.new()
		var new_ops := WorldOperations.new(loaded.world, CATALOG)
		resumed.configure(new_ops, clock, loaded.plants)
		new_ops.apply(new_ops.plan(WorldOperations.Verb.CREATE, [soil + Vector3i.UP], BlockCatalog.STONE))
		resumed.advance(due)
		_check(new_ops.world.block_at(soil) == BlockCatalog.SEEDED_EARTH and resumed.snapshot().has(soil), "Blocked growth retries without overwriting a player edit")
		new_ops.apply(new_ops.plan(WorldOperations.Verb.DESTROY, [soil + Vector3i.UP], 0))
		resumed.advance(due + PlantGrowth.RETRY_DELAY)
		_check(new_ops.world.block_at(soil) == BlockCatalog.GRASS and new_ops.world.block_at(soil + Vector3i.UP) == BlockCatalog.WOOD and new_ops.world.block_at(soil + Vector3i.UP * 3 + Vector3i.RIGHT) == BlockCatalog.LEAVES, "Growth resumes and extends its crown across a chunk boundary")
	_remove_slot(slot)

func _remove_slot(slot: String) -> void:
	for path in [slot, slot + ".bak", slot + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)

func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		push_error("FAILED: " + label)
