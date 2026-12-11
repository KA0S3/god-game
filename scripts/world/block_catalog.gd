class_name BlockCatalog
extends Resource

const AIR := 0
const GRASS := 1
const DIRT := 2
const STONE := 3
const SAND := 4
const WATER := 5
const WOOD := 6
const LEAVES := 7
const PLANKS := 8
const BRICK := 9
const ICE := 10
const BASALT := 11
const ANCHOR := 12
const SEEDED_EARTH := 15

@export var blocks: Array[BlockDefinition]
var _by_id: Dictionary[int, BlockDefinition]

func setup() -> void:
	_by_id.clear()
	for block in blocks:
		assert(block.id > AIR and not _by_id.has(block.id), "Duplicate or reserved block ID")
		_by_id[block.id] = block

func knows(id: int) -> bool:
	return id == AIR or _by_id.has(id)

func is_solid(id: int) -> bool:
	return _by_id.has(id) and _by_id[id].solid

func is_opaque(id: int) -> bool:
	return _by_id.has(id) and _by_id[id].opaque

func has_tag(id: int, tag: String) -> bool:
	return _by_id.has(id) and _by_id[id].tags.has(tag)

func title_for(id: int) -> String:
	return _by_id[id].title if _by_id.has(id) else "Air"
