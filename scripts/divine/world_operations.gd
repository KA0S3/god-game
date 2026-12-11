class_name WorldOperations
extends RefCounted

enum Verb { CREATE, DESTROY, REPLACE, MOVE, COPY, RAISE, LOWER, INFUSE }
const TITLES := ["Create", "Destroy", "Replace", "Move", "Copy", "Raise", "Lower", "Infuse"]
const IMMEDIATE_LIMIT := 128
const HISTORY_LIMIT := 48

var world: WorldData
var catalog: BlockCatalog
var occupies_avatar: Callable
var _undo: Array[BlockTransaction]
var _redo: Array[BlockTransaction]

func _init(data: WorldData, blocks: BlockCatalog) -> void:
	world = data
	catalog = blocks

func plan(verb: Verb, cells: Array[Vector3i], material: int, offset := Vector3i.ZERO,
		effect: EffectDefinition = null) -> BlockTransaction:
	var edit := BlockTransaction.new()
	edit.title = TITLES[verb]
	if cells.is_empty() or cells.size() > BlockSelection.MAX_TARGETS:
		edit.error = "Select an area within the 16,384 cell editing budget."
		return edit
	if verb in [Verb.CREATE, Verb.REPLACE] and (material == BlockCatalog.AIR or not catalog.knows(material)):
		edit.error = "Choose a valid material."
		return edit
	if verb == Verb.INFUSE and (effect == null or not catalog.knows(effect.result_block)):
		edit.error = "Choose a valid domain effect."
		return edit
	if verb in [Verb.MOVE, Verb.COPY]:
		_plan_transfer(edit, cells, offset, verb == Verb.MOVE)
	elif verb in [Verb.RAISE, Verb.LOWER]:
		_plan_elevation(edit, cells, material, verb == Verb.RAISE)
	else:
		for cell in cells:
			if not world.contains(cell):
				continue
			var old_id := world.block_at(cell)
			match verb:
				Verb.CREATE:
					if old_id == BlockCatalog.AIR:
						edit.change(cell, old_id, material)
				Verb.DESTROY:
					edit.change(cell, old_id, BlockCatalog.AIR)
				Verb.REPLACE:
					if old_id != BlockCatalog.AIR:
						edit.change(cell, old_id, material)
				Verb.INFUSE:
					if catalog.has_tag(old_id, effect.target_tag):
						edit.change(cell, old_id, effect.result_block)
	if edit.after.is_empty() and edit.error.is_empty():
		edit.error = "No eligible blocks in the selection."
	elif edit.error.is_empty():
		edit.error = validate(edit.before, edit.after)
	return edit

func validate(expected: Dictionary[Vector3i, int], values: Dictionary[Vector3i, int]) -> String:
	if expected.size() != values.size():
		return "The transaction is incomplete."
	for cell in values:
		var issue := validate_cell(cell, expected, values)
		if not issue.is_empty():
			return issue
	return ""

func plan_batch(title: String, values: Dictionary[Vector3i, int]) -> BlockTransaction:
	var edit := BlockTransaction.new()
	edit.title = title
	if values.size() > BlockSelection.MAX_TARGETS:
		edit.error = "The change exceeds the editing budget."
		return edit
	for cell in values:
		edit.change(cell, world.block_at(cell), values[cell])
	edit.error = validate(edit.before, edit.after)
	return edit

func validate_cell(cell: Vector3i, expected: Dictionary[Vector3i, int], values: Dictionary[Vector3i, int]) -> String:
	if not world.contains(cell) or not catalog.knows(values[cell]):
		return "An edit falls outside the editable world or uses an unknown material."
	if not expected.has(cell) or world.block_at(cell) != expected[cell]:
		return "The terrain changed after the operation was planned."
	if catalog.is_solid(values[cell]) and not catalog.is_solid(expected[cell]):
		if occupies_avatar.is_valid() and occupies_avatar.call(cell):
			return "Step clear of the destination."
	return ""

func apply(edit: BlockTransaction, remember := true) -> String:
	if not edit.error.is_empty():
		return edit.error
	var issue := validate(edit.before, edit.after)
	if issue.is_empty():
		for cell in edit.guards:
			if world.block_at(cell) != edit.guards[cell]:
				return "A source block changed after the operation was planned."
	if issue.is_empty():
		world.apply_cells(edit.after)
		if remember:
			record(edit)
	return issue

func record(edit: BlockTransaction) -> void:
	if edit.after.is_empty():
		return
	_undo.append(edit)
	if _undo.size() > HISTORY_LIMIT:
		_undo.pop_front()
	_redo.clear()

func undo() -> String:
	return _replay(_undo, _redo, true)

func redo() -> String:
	return _replay(_redo, _undo, false)

func _replay(from: Array[BlockTransaction], to: Array[BlockTransaction], reverse: bool) -> String:
	if from.is_empty():
		return "No edits to %s." % ("undo" if reverse else "redo")
	var edit: BlockTransaction = from.back()
	var expected := edit.after if reverse else edit.before
	var values := edit.before if reverse else edit.after
	var issue := validate(expected, values)
	if issue.is_empty():
		world.apply_cells(values)
		to.append(from.pop_back())
	return issue

func _plan_transfer(edit: BlockTransaction, cells: Array[Vector3i], offset: Vector3i, moving: bool) -> void:
	edit.atomic = true
	if offset == Vector3i.ZERO:
		edit.error = "Choose a destination away from the source."
		return
	var source: Dictionary[Vector3i, int]
	var result: Dictionary[Vector3i, int]
	for cell in cells:
		var id := world.block_at(cell)
		if id != BlockCatalog.AIR:
			source[cell] = id
			if moving:
				result[cell] = BlockCatalog.AIR
	for cell in source:
		edit.guards[cell] = source[cell]
		var destination := cell + offset
		var can_overlap := moving and source.has(destination)
		if not world.contains(destination) or (world.block_at(destination) != BlockCatalog.AIR and not can_overlap):
			edit.error = "The destination is occupied or outside the world."
			return
		result[destination] = source[cell]
	for cell in result:
		edit.change(cell, world.block_at(cell), result[cell])

func _plan_elevation(edit: BlockTransaction, cells: Array[Vector3i], material: int, raising: bool) -> void:
	var columns: Dictionary[Vector2i, bool]
	for cell in cells:
		var column := Vector2i(cell.x, cell.z)
		if columns.has(column):
			continue
		columns[column] = true
		var top := world.top_solid(column.x, column.y, catalog)
		var surface := Vector3i(column.x, top, column.y)
		var destination := surface + Vector3i.UP if raising else surface
		if not world.contains(destination):
			continue
		var old_id := world.block_at(destination)
		if raising:
			if old_id == BlockCatalog.AIR or old_id == BlockCatalog.WATER:
				var surface_id := world.block_at(surface)
				var chosen := surface_id if catalog.has_tag(surface_id, "terrain") else material
				if catalog.is_solid(chosen):
					edit.change(destination, old_id, chosen)
		elif catalog.has_tag(old_id, "terrain"):
			edit.change(destination, old_id, BlockCatalog.AIR)
