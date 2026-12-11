class_name WorldSave
extends RefCounted

const VERSION := 1
const SLOT := "user://world-v1.dat"
const MAX_BYTES := 32 * 1024 * 1024
const CHECKSUM_BYTES := 32

static func write(world: WorldData, position: Vector3, clock: WorldClock, work: GreatWork,
		slot: String = SLOT, plants: Dictionary = {}, flying: bool = false) -> Error:
	var temporary := slot + ".tmp"
	var backup := slot + ".bak"
	var payload := {"version": VERSION, "generator": StarterTerrain.VERSION, "seed": world.terrain.seed,
		"bounds": world.bounds, "position": position, "minute": clock.minute,
		"chunks": _encode_edits(world.snapshot_edits()), "work": work.snapshot() if work != null else null,
		"plants": plants, "flying": flying}
	var bytes := var_to_bytes(payload)
	if bytes.size() > MAX_BYTES:
		return ERR_OUT_OF_MEMORY
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_buffer(_checksum(bytes))
	file.store_buffer(bytes)
	file.flush()
	var status := file.get_error()
	file.close()
	if status != OK:
		return status
	if FileAccess.file_exists(slot):
		if not _read(slot).is_empty():
			status = DirAccess.rename_absolute(slot, backup)
		else:
			status = DirAccess.remove_absolute(slot)
		if status != OK:
			return status
	return DirAccess.rename_absolute(temporary, slot)

static func load_slot(catalog: BlockCatalog, bounds: AABB, slot: String = SLOT) -> Dictionary:
	for path in [slot, slot + ".bak"]:
		var data := _read(path)
		if data.is_empty() or data.get("bounds") != bounds:
			continue
		var world := WorldData.new(data.seed, bounds)
		var edits := _decode_edits(data.chunks, world, catalog)
		if edits.size() != 1:
			continue
		var changes: Dictionary[Vector3i, int] = edits[0]
		world.apply_cells(changes)
		var plants: Variant = data.get("plants", {})
		if not _valid_plants(plants, world):
			continue
		var work: GreatWork
		if data.get("work") != null:
			work = GreatWork.restore(data.work, world, catalog)
			if work == null:
				continue
		return {"world": world, "position": data.position, "flying": data.get("flying", false),
			"minute": data.minute, "work": work,
			"plants": plants, "recovered": path != slot}
	return {}

static func _read(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var length := file.get_length()
	if length < CHECKSUM_BYTES + 8 or length > MAX_BYTES + CHECKSUM_BYTES:
		return {}
	var checksum := file.get_buffer(CHECKSUM_BYTES)
	var raw := file.get_buffer(length - CHECKSUM_BYTES)
	if raw.size() != length - CHECKSUM_BYTES or _checksum(raw) != checksum:
		return {}
	var value: Variant = bytes_to_var(raw)
	if typeof(value) != TYPE_DICTIONARY:
		return {}
	var data: Dictionary = value
	if data.get("version") != VERSION or data.get("generator") != StarterTerrain.VERSION:
		return {}
	if typeof(data.get("seed")) != TYPE_INT or typeof(data.get("minute")) != TYPE_INT or data.minute < 0:
		return {}
	if typeof(data.get("position")) != TYPE_VECTOR3 or not data.position.is_finite():
		return {}
	if typeof(data.get("flying", false)) != TYPE_BOOL:
		return {}
	if typeof(data.get("chunks")) != TYPE_DICTIONARY:
		return {}
	return data

static func _checksum(bytes: PackedByteArray) -> PackedByteArray:
	var hash_state := HashingContext.new()
	hash_state.start(HashingContext.HASH_SHA256)
	hash_state.update(bytes)
	return hash_state.finish()

static func _encode_edits(chunks: Dictionary) -> Dictionary:
	var encoded := {}
	for key: Vector3i in chunks:
		var packed := PackedInt32Array()
		for index: int in chunks[key]:
			packed.append(index)
			packed.append(chunks[key][index])
		encoded[key] = packed
	return encoded

static func _valid_plants(schedule: Variant, world: WorldData) -> bool:
	if typeof(schedule) != TYPE_DICTIONARY:
		return false
	for cell in schedule:
		if typeof(cell) != TYPE_VECTOR3I or typeof(schedule[cell]) != TYPE_INT or schedule[cell] < 0:
			return false
		if world.block_at(cell) != BlockCatalog.SEEDED_EARTH:
			return false
	return true

# An array distinguishes a valid empty world from invalid data.
static func _decode_edits(chunks: Dictionary, world: WorldData, catalog: BlockCatalog) -> Array:
	var edits: Dictionary[Vector3i, int]
	var minimum := WorldData.chunk_of(Vector3i(world.bounds.position))
	var maximum := WorldData.chunk_of(Vector3i(world.bounds.end) - Vector3i.ONE)
	for key in chunks:
		if typeof(key) != TYPE_VECTOR3I or key.clamp(minimum, maximum) != key:
			return []
		var packed: Variant = chunks[key]
		if typeof(packed) != TYPE_PACKED_INT32_ARRAY or packed.size() % 2 != 0 or packed.size() > WorldData.VOLUME * 2:
			return []
		var origin: Vector3i = key * WorldData.SIDE
		for pair in range(0, packed.size(), 2):
			var index: int = packed[pair]
			var id: int = packed[pair + 1]
			if index < 0 or index >= WorldData.VOLUME or not catalog.knows(id):
				return []
			var cell := origin + WorldData.local_cell(index)
			if not world.contains(cell) or edits.has(cell):
				return []
			edits[cell] = id
	return [edits]
