class_name StarterTerrain
extends RefCounted

const CRATER := Vector2i(4, -4)
const WATER_LEVEL := 2
const VERSION := 1

var seed: int
var _height := FastNoiseLite.new()
var _detail := FastNoiseLite.new()

func _init(world_seed: int) -> void:
	seed = world_seed
	_height.seed = seed
	_height.frequency = 0.046
	_detail.seed = seed ^ 16381
	_detail.frequency = 0.15

func elevation(x: int, z: int) -> int:
	var crater_distance := Vector2(x - CRATER.x, z - CRATER.y).length()
	var hills := 5.0 + _height.get_noise_2d(x, z) * 8.0 + _detail.get_noise_2d(x, z) * 1.9
	var river_center := -18.0 + sin(float(z) * 0.105) * 4.0
	var river := 1.0 - smoothstep(1.4, 5.5, absf(float(x) - river_center))
	hills = lerpf(hills, 0.0, river)
	if crater_distance < 12.0:
		var rim := 4.0
		if x > CRATER.x and z > CRATER.y:
			rim -= smoothstep(0.0, 7.0, minf(x - CRATER.x, z - CRATER.y)) * 2.0
		var bowl := 3.0 + smoothstep(3.0, 9.0, crater_distance) * rim
		hills = lerpf(bowl, hills, smoothstep(8.0, 12.0, crater_distance))
	return floori(hills)

func baseline(cell: Vector3i, surface: int) -> int:
	if cell.x == CRATER.x and cell.z == CRATER.y and cell.y == surface + 1:
		return BlockCatalog.ANCHOR
	if cell.y < surface - 2:
		return BlockCatalog.STONE
	if cell.y < surface:
		return BlockCatalog.DIRT
	if cell.y == surface:
		if surface <= WATER_LEVEL + 1 and Vector2(cell.x - CRATER.x, cell.z - CRATER.y).length() > 8.0:
			return BlockCatalog.SAND
		return BlockCatalog.GRASS
	if cell.y <= WATER_LEVEL:
		return BlockCatalog.WATER
	return BlockCatalog.AIR

func tree_height(x: int, z: int) -> int:
	if Vector2(x - CRATER.x, z - CRATER.y).length() < 19.0 or elevation(x, z) < 4:
		return 0
	var grid_x := posmod(x, 5)
	var grid_z := posmod(z, 5)
	var hash_value := (x * 73856093) ^ (z * 19349663) ^ seed
	if grid_x != 2 or grid_z != 2 or posmod(hash_value, 9) > 4:
		return 0
	return 3 + posmod(hash_value, 2)
