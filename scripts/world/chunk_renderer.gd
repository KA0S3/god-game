class_name ChunkRenderer
extends Node3D

const TERRAIN_LAYER := 1
var world: WorldData
var catalog: BlockCatalog
var _library: MeshLibrary
var _maps: Dictionary[Vector3i, GridMap]
var _active_columns: Dictionary[Vector2i, bool]

func configure(data: WorldData, blocks: BlockCatalog) -> void:
	if world != null:
		world.cells_changed.disconnect(_refresh_cells)
		for map in _maps.values():
			remove_child(map)
			map.queue_free()
		_maps.clear()
		_active_columns.clear()
	world = data
	catalog = blocks
	_library = _make_library()
	world.cells_changed.connect(_refresh_cells)

func focus(cell: Vector3i, radius: int) -> void:
	var center := WorldData.chunk_of(cell)
	var minimum := WorldData.chunk_of(Vector3i(world.bounds.position))
	var maximum := WorldData.chunk_of(Vector3i(world.bounds.end) - Vector3i.ONE)
	var wanted: Dictionary[Vector2i, bool]
	for z in range(maxi(minimum.z, center.z - radius), mini(maximum.z, center.z + radius) + 1):
		for x in range(maxi(minimum.x, center.x - radius), mini(maximum.x, center.x + radius) + 1):
			var column := Vector2i(x, z)
			wanted[column] = true
			if not _active_columns.has(column):
				for y in range(minimum.y, maximum.y + 1):
					_load_chunk(Vector3i(x, y, z))
	for key in _maps.keys():
		if not wanted.has(Vector2i(key.x, key.z)):
			var map := _maps[key]
			remove_child(map)
			map.queue_free()
			_maps.erase(key)
			world.evict_baseline(key)
	_active_columns = wanted

func rendered_item(cell: Vector3i) -> int:
	var key := WorldData.chunk_of(cell)
	if not _maps.has(key):
		return GridMap.INVALID_CELL_ITEM
	return _maps[key].get_cell_item(cell - key * WorldData.SIDE)

func is_loaded(cell: Vector3i) -> bool:
	var key := WorldData.chunk_of(cell)
	return _active_columns.has(Vector2i(key.x, key.z))

func _load_chunk(key: Vector3i) -> void:
	var map := GridMap.new()
	map.name = "Chunk_%d_%d_%d" % [key.x, key.y, key.z]
	map.position = Vector3(key * WorldData.SIDE)
	map.cell_size = Vector3.ONE
	map.cell_octant_size = 8
	map.collision_layer = TERRAIN_LAYER
	map.collision_mask = 0
	map.mesh_library = _library
	add_child(map)
	_maps[key] = map
	var origin := key * WorldData.SIDE
	var blocks := world.chunk_blocks(key)
	for index in WorldData.VOLUME:
		var id := blocks[index]
		if id == BlockCatalog.AIR:
			continue
		var local := WorldData.local_cell(index)
		var cell := origin + local
		if world.contains(cell) and _is_exposed(cell, id):
			map.set_cell_item(local, id)

func _refresh_cells(cells: Array[Vector3i]) -> void:
	var affected: Dictionary[Vector3i, bool]
	for cell in cells:
		affected[cell] = true
		for neighbor: Vector3i in WorldData.NEIGHBORS:
			affected[cell + neighbor] = true
	for cell in affected:
		var key := WorldData.chunk_of(cell)
		if not _maps.has(key):
			continue
		var map := _maps[key]
		var local := cell - key * WorldData.SIDE
		var id := world.block_at(cell)
		var item := id if id != BlockCatalog.AIR and _is_exposed(cell, id) else GridMap.INVALID_CELL_ITEM
		if map.get_cell_item(local) != item:
			map.set_cell_item(local, item)

func _is_exposed(cell: Vector3i, id: int) -> bool:
	for offset: Vector3i in WorldData.NEIGHBORS:
		var neighbor := cell + offset
		# The bottom is a cross-section of the scenario, with no play space underneath.
		if neighbor.y < world.bounds.position.y:
			continue
		var other := world.block_at(neighbor)
		if other == BlockCatalog.AIR or (other != id and not catalog.is_opaque(other)):
			return true
	return false

func _make_library() -> MeshLibrary:
	var library := MeshLibrary.new()
	var cube := BoxShape3D.new()
	for block in catalog.blocks:
		library.create_item(block.id)
		library.set_item_name(block.id, block.title)
		var mesh := block.mesh
		if mesh == null:
			var material := StandardMaterial3D.new()
			material.albedo_color = block.color
			material.roughness = 0.95
			if block.id == BlockCatalog.ANCHOR:
				material.emission_enabled = true
				material.emission = Color("#50b9a8")
				material.emission_energy_multiplier = 0.45
			var box := BoxMesh.new()
			box.material = material
			mesh = box
		library.set_item_mesh(block.id, mesh)
		if block.solid:
			var collision := block.collision if block.collision != null else cube
			library.set_item_shapes(block.id, [collision, Transform3D.IDENTITY])
	return library
