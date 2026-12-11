class_name WorldEditor
extends Node

signal edit_requested(edit: BlockTransaction)
signal status_changed(message: String)

const READY_COLOR := Color("#f5db9c")
const SOURCE_COLOR := Color("#93ded1")
const INVALID_COLOR := Color("#e68f7e")

var camera: Camera3D
var renderer: ChunkRenderer
var operations: WorldOperations
var hud: WorldHud
var preview: EditPreview
var locked := false
var proposal: BlockTransaction
var _held := false
var _anchor: Vector3i
var _source: Array[Vector3i]
var _source_origin: Vector3i
var _stroke: Dictionary[Vector3i, bool]
var _last_hit: BlockPicker.Hit
var _last_tip: Vector3i
var _dirty := true

func configure(world_ops: WorldOperations) -> void:
	if operations != null:
		operations.world.cells_changed.disconnect(_invalidate_cells)
	operations = world_ops
	operations.world.cells_changed.connect(_invalidate_cells)
	clear()

func clear() -> void:
	_held = false
	_source.clear()
	_stroke.clear()
	_dirty = true

func _invalidate_cells(_cells: Array[Vector3i]) -> void:
	_dirty = true

func _process(_delta: float) -> void:
	if proposal != null:
		if _dirty:
			preview.show_cells(proposal.after.keys(), READY_COLOR)
			hud.show_target("Review the proposed changes.")
			_dirty = false
		return
	if operations == null or locked or hud.point_is_over_ui():
		if _dirty or _last_hit != null:
			preview.show_cells([], READY_COLOR)
			if locked:
				hud.show_target("")
			_last_hit = null
			_dirty = false
		return
	if _held and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		clear()
	var hit := _pick(get_viewport().get_mouse_position())
	if hit == null:
		if _dirty or _last_hit != null:
			preview.show_cells(_source, SOURCE_COLOR)
			hud.show_target("Point at a block to begin.")
		_last_hit = null
		_dirty = false
		return
	var tip := _target(hit)
	if not _dirty and _last_hit != null and _last_hit.cell == hit.cell and _last_tip == tip:
		return
	_last_hit = hit
	_last_tip = tip
	_dirty = false
	if _held:
		_extend_stroke(tip)
	var cells := _targets(tip)
	var edit := _plan(cells, tip)
	var name_text := operations.catalog.title_for(operations.world.block_at(hit.cell))
	if _is_transfer() and _source.is_empty():
		preview.show_cells(cells, SOURCE_COLOR)
		hud.show_target("%s · Select a source" % name_text)
	elif not edit.error.is_empty():
		preview.show_cells(cells if _source.is_empty() else _project_source(tip), INVALID_COLOR)
		hud.show_target("%s\n%s" % [name_text, edit.error])
	else:
		preview.show_cells(edit.after.keys(), READY_COLOR)
		hud.show_target("%s · %d %s" % [name_text, edit.after.size(),
			"changes · Great Work" if edit.after.size() > WorldOperations.IMMEDIATE_LIMIT else "changes"])

func click(position: Vector2, pressed: bool) -> void:
	if locked or proposal != null:
		return
	var hit := _pick(position)
	if hit == null:
		if not pressed:
			clear()
		return
	var tip := _target(hit)
	if pressed:
		_anchor = tip
		if hud.shape == BlockSelection.Shape.POINT or not _source.is_empty():
			_submit(_targets(tip), tip)
		else:
			_held = true
			_stroke.clear()
			_extend_stroke(tip)
			_dirty = true
	elif _held:
		_extend_stroke(tip)
		var targets := _targets(tip)
		_held = false
		_stroke.clear()
		_submit(targets, tip)

func _submit(cells: Array[Vector3i], tip: Vector3i) -> void:
	_dirty = true
	if _is_transfer() and _source.is_empty():
		for cell in cells:
			if operations.world.block_at(cell) != BlockCatalog.AIR:
				_source.append(cell)
		_source_origin = tip
		status_changed.emit("Click an empty destination beside a block." if not _source.is_empty() else "Select a source that contains blocks.")
		return
	var edit := _plan(cells, tip)
	if not edit.error.is_empty():
		status_changed.emit(edit.error)
		return
	clear()
	edit_requested.emit(edit)

func _pick(position: Vector2) -> BlockPicker.Hit:
	return BlockPicker.cast(operations.world, camera.project_ray_origin(position),
		camera.project_ray_normal(position), camera.far, renderer.is_loaded)

func _target(hit: BlockPicker.Hit) -> Vector3i:
	if hud.verb == WorldOperations.Verb.CREATE or not _source.is_empty():
		return hit.cell + hit.normal
	return hit.cell

func _is_transfer() -> bool:
	return hud.verb in [WorldOperations.Verb.MOVE, WorldOperations.Verb.COPY]

func _targets(tip: Vector3i) -> Array[Vector3i]:
	if not _source.is_empty():
		return _source
	if _held and hud.shape == BlockSelection.Shape.BRUSH:
		return _stroke.keys()
	var anchor := _anchor if _held else tip
	return BlockSelection.resolve(hud.shape, anchor, tip, hud.radius, hud.layers)

func _extend_stroke(tip: Vector3i) -> void:
	if hud.shape != BlockSelection.Shape.BRUSH or _stroke.size() > BlockSelection.MAX_TARGETS:
		return
	for cell in BlockSelection.resolve(hud.shape, tip, tip, hud.radius, hud.layers):
		_stroke[cell] = true
		if _stroke.size() > BlockSelection.MAX_TARGETS:
			return

func _project_source(tip: Vector3i) -> Array[Vector3i]:
	var cells: Array[Vector3i] = []
	for cell in _source:
		cells.append(cell + tip - _source_origin)
	return cells

func _plan(cells: Array[Vector3i], tip: Vector3i) -> BlockTransaction:
	return operations.plan(hud.verb, cells, hud.material, tip - _source_origin, hud.effect)
