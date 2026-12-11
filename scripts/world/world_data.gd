class_name WorldData
extends RefCounted

signal cells_changed(cells: Array[Vector3i])

const SIDE := 16
const VOLUME := SIDE * SIDE * SIDE
const DEFAULT_BOUNDS := AABB(Vector3(-32, -8, -32), Vector3(64, 32, 64))
const NEIGHBORS := [Vector3i.LEFT, Vector3i.RIGHT, Vector3i.UP, Vector3i.DOWN, Vector3i.FORWARD, Vector3i.BACK]

var bounds: AABB
var terrain: StarterTerrain
var _chunks: Dictionary[Vector3i, PackedInt32Array]
var _overrides: Dictionary[Vector3i, Dictionary]

func _init(seed: int, scenario_bounds: AABB = DEFAULT_BOUNDS) -> void:
	terrain = StarterTerrain.new(seed)
	bounds = scenario_bounds

static func chunk_of(cell: Vector3i) -> Vector3i:
	return Vector3i(cell.x >> 4, cell.y >> 4, cell.z >> 4)

static func local_index(local: Vector3i) -> int:
	return local.x + SIDE * (local.z + SIDE * local.y)

static func local_cell(index: int) -> Vector3i:
	return Vector3i(index % SIDE, index / (SIDE * SIDE), (index / SIDE) % SIDE)

func contains(cell: Vector3i) -> bool:
	return bounds.has_point(Vector3(cell) + Vector3.ONE * 0.5)

func block_at(cell: Vector3i) -> int:
	if not contains(cell):
		return BlockCatalog.AIR
	var key := chunk_of(cell)
	var index := local_index(cell - key * SIDE)
	if _overrides.has(key) and _overrides[key].has(index):
		return _overrides[key][index]
	return _baseline_for(key)[index]

func top_solid(x: int, z: int, catalog: BlockCatalog) -> int:
	for y in range(ceili(bounds.end.y) - 1, floori(bounds.position.y) - 1, -1):
		if catalog.is_solid(block_at(Vector3i(x, y, z))):
			return y
	return floori(bounds.position.y) - 1

# Call through WorldOperations after the complete transaction has been validated.
func apply_cells(values: Dictionary[Vector3i, int]) -> void:
	if values.is_empty():
		return
	for cell in values:
		var key := chunk_of(cell)
		var index := local_index(cell - key * SIDE)
		var edits: Dictionary = _overrides.get(key, {})
		if values[cell] == _baseline_for(key)[index]:
			edits.erase(index)
		else:
			edits[index] = values[cell]
		if edits.is_empty():
			_overrides.erase(key)
		else:
			_overrides[key] = edits
	cells_changed.emit(values.keys())

func snapshot_edits() -> Dictionary:
	return _overrides.duplicate(true)

func evict_baseline(key: Vector3i) -> void:
	_chunks.erase(key)

func chunk_blocks(key: Vector3i) -> PackedInt32Array:
	var blocks := _baseline_for(key).duplicate()
	if _overrides.has(key):
		for index: int in _overrides[key]:
			blocks[index] = _overrides[key][index]
	return blocks

func _baseline_for(key: Vector3i) -> PackedInt32Array:
	if _chunks.has(key):
		return _chunks[key]
	var origin := key * SIDE
	var data := PackedInt32Array()
	data.resize(VOLUME)
	for z in SIDE:
		for x in SIDE:
			var surface := terrain.elevation(origin.x + x, origin.z + z)
			for y in SIDE:
				var local := Vector3i(x, y, z)
				data[local_index(local)] = terrain.baseline(origin + local, surface)
	for z in range(origin.z - 2, origin.z + SIDE + 2):
		for x in range(origin.x - 2, origin.x + SIDE + 2):
			var height := terrain.tree_height(x, z)
			if height == 0 or not contains(Vector3i(x, 0, z)):
				continue
			var ground := terrain.elevation(x, z)
			for dz in range(-2, 3):
				for dx in range(-2, 3):
					for dy in range(1, height + 2):
						var local := Vector3i(x + dx, ground + dy, z + dz) - origin
						if not AABB(Vector3.ZERO, Vector3.ONE * SIDE).has_point(Vector3(local) + Vector3.ONE * 0.5):
							continue
						var index := local_index(local)
						if dx == 0 and dz == 0 and dy <= height:
							if data[index] == BlockCatalog.AIR or data[index] == BlockCatalog.LEAVES:
								data[index] = BlockCatalog.WOOD
						elif dy >= height - 1 and absi(dx) + absi(dz) + absi(dy - height) <= 3 and data[index] == BlockCatalog.AIR:
							data[index] = BlockCatalog.LEAVES
	_chunks[key] = data
	return data
