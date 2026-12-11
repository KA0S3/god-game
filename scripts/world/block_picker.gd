class_name BlockPicker
extends RefCounted

class Hit:
	var cell: Vector3i
	var normal: Vector3i

# Walk the authoritative voxel grid. This sees fluids and newly edited cells immediately.
static func cast(data: WorldData, origin: Vector3, direction: Vector3, distance: float,
		visible_cell: Callable = Callable()) -> Hit:
	if direction.is_zero_approx():
		return null
	var ray := direction.normalized()
	var sample := origin + ray * 0.0001
	var cell := Vector3i(sample.floor())
	var step := Vector3i(int(signf(ray.x)), int(signf(ray.y)), int(signf(ray.z)))
	var stride := Vector3(INF, INF, INF)
	var crossings := Vector3(INF, INF, INF)
	for axis in 3:
		if step[axis] == 0:
			continue
		stride[axis] = absf(1.0 / ray[axis])
		var boundary := cell[axis] + (1 if step[axis] > 0 else 0)
		crossings[axis] = (boundary - origin[axis]) / ray[axis]
	var traveled := 0.0
	var normal := Vector3i.ZERO
	while traveled <= distance:
		if (not visible_cell.is_valid() or visible_cell.call(cell)) and data.block_at(cell) != BlockCatalog.AIR:
			var hit := Hit.new()
			hit.cell = cell
			hit.normal = normal
			return hit
		var axis: int = crossings.min_axis_index()
		traveled = crossings[axis]
		crossings[axis] += stride[axis]
		cell[axis] += step[axis]
		normal = Vector3i.ZERO
		normal[axis] = -step[axis]
	return null
