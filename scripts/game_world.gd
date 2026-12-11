extends Node3D

const CAMERA_OFFSET := Vector3(38, 38, 38)
const MEDITATION_SPEED := 8

@export var catalog: BlockCatalog
@export var domains: Array[DomainDefinition]
@export var world_seed := 46291
@export var scenario_bounds := WorldData.DEFAULT_BOUNDS
@export_range(1, 8) var render_radius := 2

@onready var camera: Camera3D = $Camera
var world: WorldData
var operations: WorldOperations
var clock := WorldClock.new()
var plants := PlantGrowth.new()
var renderer := ChunkRenderer.new()
var avatar := DivineAvatar.new()
var hud := WorldHud.new()
var editor := WorldEditor.new()
var work: GreatWork
var pending: BlockTransaction
var save_slot := WorldSave.SLOT
var _focus := Vector3i(1000000, 0, 1000000)
var _zoom := 25.0
var _meditating := false
var _last_speed := 1

func _ready() -> void:
	_register_controls()
	catalog.setup()
	add_child(renderer)
	add_child(avatar)
	add_child(hud)
	hud.build(catalog, domains)
	var preview := EditPreview.new()
	add_child(preview)
	add_child(editor)
	editor.camera = camera
	editor.renderer = renderer
	editor.hud = hud
	editor.preview = preview
	editor.edit_requested.connect(_request_edit)
	editor.status_changed.connect(hud.show_notice)
	hud.changed.connect(_clear_selection)
	hud.action_requested.connect(_action)
	avatar.camera = camera
	clock.tick.connect(_tick)
	var fresh := WorldData.new(world_seed, scenario_bounds)
	_install_world(fresh, _spawn_position(fresh))
	hud.show_time(clock, avatar.flight)

func _physics_process(delta: float) -> void:
	clock.advance(delta)
	if avatar.position.y < scenario_bounds.position.y - 8.0:
		_return_to_spawn()
	_update_focus()

func _process(delta: float) -> void:
	var target := avatar.global_position + Vector3.UP * 0.28
	camera.global_position = camera.global_position.lerp(target + CAMERA_OFFSET, 1.0 - exp(-delta * 9.0))
	camera.size = lerpf(camera.size, _zoom, 1.0 - exp(-delta * 10.0))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				editor.click(event.position, event.pressed)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					_zoom = clampf(_zoom + (-2.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 2.0), 13.0, 56.0)
			MOUSE_BUTTON_RIGHT:
				if event.pressed:
					_clear_selection()
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.ctrl_pressed:
		match event.keycode:
			KEY_Z: _action(&"undo")
			KEY_Y: _action(&"redo")
			KEY_S: _action(&"save")
		return
	if event.keycode >= KEY_1 and event.keycode <= KEY_8:
		hud.select_verb(event.keycode - KEY_1)
	match event.keycode:
		KEY_TAB: hud.select_shape((int(hud.shape) + 1) % 3)
		KEY_ESCAPE: _clear_selection()
		KEY_F:
			if not _meditating:
				avatar.flight = not avatar.flight
				hud.show_time(clock, avatar.flight)
		KEY_P: _action(&"pause")
		KEY_M: _action(&"meditate")
		KEY_ENTER: _action(&"confirm")
		KEY_F5: _action(&"save")
		KEY_F9: _action(&"load")

func _register_controls() -> void:
	var bindings := {"walk_left": KEY_A, "walk_right": KEY_D, "walk_up": KEY_W, "walk_down": KEY_S,
		"jump": KEY_SPACE, "descend": KEY_SHIFT}
	for action: String in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.physical_keycode = bindings[action]
			InputMap.action_add_event(action, key)

func _install_world(data: WorldData, position: Vector3, plant_schedule: Dictionary = {}, flying := false) -> void:
	world = data
	renderer.configure(world, catalog)
	operations = WorldOperations.new(world, catalog)
	operations.occupies_avatar = avatar.contains_cell
	plants.configure(operations, clock, plant_schedule)
	editor.configure(operations)
	avatar.world_bounds = data.bounds
	avatar.flight = flying
	avatar.position = position
	avatar.velocity = Vector3.ZERO
	if not _valid_avatar_position(data, position):
		_return_to_spawn()
	camera.position = avatar.position + CAMERA_OFFSET + Vector3.UP * 0.28
	camera.look_at(avatar.position + Vector3.UP * 0.28)
	_focus = Vector3i(1000000, 0, 1000000)
	_update_focus()

func _spawn_position(data: WorldData) -> Vector3:
	var x := clampi(StarterTerrain.CRATER.x - 3, floori(data.bounds.position.x), ceili(data.bounds.end.x) - 1)
	var z := clampi(StarterTerrain.CRATER.y - 2, floori(data.bounds.position.z), ceili(data.bounds.end.z) - 1)
	var top := data.top_solid(x, z, catalog)
	if top < data.bounds.position.y:
		top = ceili(data.bounds.end.y)
	return Vector3(x + 0.5, top + 1.0 + DivineAvatar.BODY_HALF + 0.04, z + 0.5)

func _return_to_spawn() -> void:
	avatar.position = _spawn_position(world)
	avatar.velocity = Vector3.ZERO
	if floori(avatar.position.y) > world.bounds.end.y:
		avatar.flight = true
	hud.show_time(clock, avatar.flight)

func _valid_avatar_position(data: WorldData, position: Vector3) -> bool:
	var space := data.bounds
	space.size.y += 8.0
	if not space.has_point(position):
		return false
	var half := Vector3(DivineAvatar.BODY_RADIUS, DivineAvatar.BODY_HALF, DivineAvatar.BODY_RADIUS)
	var low := Vector3i((position - half + Vector3.ONE * 0.035).floor())
	var high := Vector3i((position + half - Vector3.ONE * 0.035).floor())
	for y in range(low.y, high.y + 1):
		for z in range(low.z, high.z + 1):
			for x in range(low.x, high.x + 1):
				if catalog.is_solid(data.block_at(Vector3i(x, y, z))):
					return false
	return true

func _update_focus() -> void:
	var cell := Vector3i(avatar.position.floor())
	var focus := WorldData.chunk_of(cell)
	if focus.x != _focus.x or focus.z != _focus.z:
		_focus = focus
		renderer.focus(cell, render_radius)

func _request_edit(edit: BlockTransaction) -> void:
	if edit.after.size() > WorldOperations.IMMEDIATE_LIMIT:
		if work != null and work.status in ["running", "paused"]:
			hud.show_notice("Finish or cancel the current Great Work first.")
			return
		pending = edit
		editor.proposal = edit
		hud.show_notice("Confirm the Great Work to begin meditation. Esc clears the proposal.")
		_refresh_work()
	else:
		_report(operations.apply(edit), "%s · %d blocks changed" % [edit.title, edit.after.size()])

func _action(action: StringName) -> void:
	match action:
		&"undo":
			if not _meditating:
				_report(operations.undo(), "Undid the last edit.")
		&"redo":
			if not _meditating:
				_report(operations.redo(), "Restored the last edit.")
		&"save":
			var issue := WorldSave.write(world, avatar.position, clock, work, save_slot, plants.snapshot(), avatar.flight)
			hud.show_notice("World saved." if issue == OK else "Save failed (%s)." % error_string(issue))
		&"load":
			_load_world()
		&"pause":
			if clock.speed > 0:
				clock.speed = 0
			else:
				clock.speed = MEDITATION_SPEED if _meditating else _last_speed
			hud.show_time(clock, avatar.flight)
		&"speed":
			if not _meditating:
				var rates := [1, 4, 12]
				_last_speed = rates[(rates.find(_last_speed) + 1) % rates.size()]
				clock.speed = _last_speed
				hud.show_time(clock, avatar.flight)
		&"confirm":
			if pending != null:
				work = GreatWork.new(pending)
				pending = null
				editor.proposal = null
				_set_meditation(true)
				hud.show_notice("Meditating. Press M to wake and pause the work.")
		&"meditate":
			if work != null and work.status in ["running", "paused"]:
				_set_meditation(not _meditating)
		&"cancel_work":
			if work != null and work.status in ["running", "paused"]:
				work.cancel(operations)
				_set_meditation(false)
				hud.show_notice("Work cancelled. Completed changes remain and can be undone.")

func _load_world() -> void:
	var data := WorldSave.load_slot(catalog, scenario_bounds, save_slot)
	if data.is_empty():
		hud.show_notice("No valid save in this world slot.")
		return
	_clear_selection()
	_meditating = false
	avatar.meditating = false
	editor.locked = false
	clock.reset(data.minute)
	_last_speed = 1
	work = data.work
	if work != null and work.status == "running":
		work.status = "paused"
	_install_world(data.world, data.position, data.plants, data.flying)
	_refresh_work()
	hud.show_time(clock, avatar.flight)
	hud.show_notice("Recovered the previous save." if data.recovered else "World loaded.")

func _clear_selection() -> void:
	editor.clear()
	pending = null
	editor.proposal = null
	_refresh_work()

func _set_meditation(enabled: bool) -> void:
	_meditating = enabled
	editor.locked = enabled
	editor.clear()
	avatar.meditating = enabled
	clock.speed = MEDITATION_SPEED if enabled else _last_speed
	if work != null and work.status in ["running", "paused"]:
		work.status = "running" if enabled else "paused"
	hud.show_time(clock, avatar.flight)
	_refresh_work()

func _tick(_minute: int) -> void:
	if work != null and work.status == "running":
		work.advance(operations)
		if work.status == "complete":
			_set_meditation(false)
			var message := "Great Work complete." if work.conflicts == 0 else "Great Work complete. Conflicting targets were skipped."
			hud.show_notice(message)
		_refresh_work()
	plants.advance(clock.minute)
	hud.show_time(clock, avatar.flight)

func _refresh_work() -> void:
	hud.show_work(work, pending, _meditating)

func _report(issue: String, success: String) -> void:
	hud.show_notice(success if issue.is_empty() else issue)
