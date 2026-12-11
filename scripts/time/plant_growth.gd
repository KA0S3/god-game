class_name PlantGrowth
extends RefCounted

const MAX_UPDATES_PER_TICK := 24
const RETRY_DELAY := 12
const BRANCHES := [Vector3i.LEFT, Vector3i.RIGHT, Vector3i.FORWARD, Vector3i.BACK]

var _operations: WorldOperations
var _clock: WorldClock
var _due: Dictionary[Vector3i, int]
var _buckets: Dictionary[int, Array]
var _next_minute := -1

func configure(operations: WorldOperations, clock: WorldClock, schedule: Dictionary = {}) -> void:
	if _operations != null:
		_operations.world.cells_changed.disconnect(_observe)
	_operations = operations
	_clock = clock
	_due.clear()
	_buckets.clear()
	_next_minute = -1
	for cell: Vector3i in schedule:
		_schedule(cell, schedule[cell])
	_operations.world.cells_changed.connect(_observe)

func _observe(cells: Array[Vector3i]) -> void:
	for cell in cells:
		if _operations.world.block_at(cell) == BlockCatalog.SEEDED_EARTH:
			if not _due.has(cell) and _operations.world.contains(cell + Vector3i.UP * 3):
				var offset := posmod(cell.x * 41 + cell.z * 37 + cell.y * 17 + _operations.world.terrain.seed, 7)
				_schedule(cell, _clock.minute + 18 + offset)
		else:
			_due.erase(cell)

func snapshot() -> Dictionary:
	return _due.duplicate()

func advance(minute: int) -> void:
	for update in MAX_UPDATES_PER_TICK:
		if _next_minute < 0 or _next_minute > minute:
			return
		var due := _next_minute
		var bucket := _buckets[due]
		var cell: Vector3i = bucket.pop_back()
		if bucket.is_empty():
			_buckets.erase(due)
			_next_minute = -1 if _buckets.is_empty() else _buckets.keys().min()
		if _due.get(cell, -1) != due:
			continue
		_due.erase(cell)
		if not _grow(cell):
			_schedule(cell, minute + RETRY_DELAY)

func _schedule(cell: Vector3i, minute: int) -> void:
	_due[cell] = minute
	if not _buckets.has(minute):
		_buckets[minute] = []
	_buckets[minute].append(cell)
	if _next_minute < 0 or minute < _next_minute:
		_next_minute = minute

func _grow(cell: Vector3i) -> bool:
	var world := _operations.world
	if world.block_at(cell) != BlockCatalog.SEEDED_EARTH:
		return true
	var crown := cell + Vector3i.UP * 3
	var changes: Dictionary[Vector3i, int] = {cell: BlockCatalog.GRASS}
	for layer in range(1, 4):
		var above := cell + Vector3i.UP * layer
		if not world.contains(above) or world.block_at(above) != BlockCatalog.AIR:
			return false
		changes[above] = BlockCatalog.WOOD if layer < 3 else BlockCatalog.LEAVES
	for branch: Vector3i in BRANCHES:
		var foliage := crown + branch
		if world.contains(foliage) and world.block_at(foliage) == BlockCatalog.AIR:
			changes[foliage] = BlockCatalog.LEAVES
	return _operations.apply(_operations.plan_batch("Tree growth", changes), false).is_empty()
