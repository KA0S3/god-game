class_name BlockSelection
extends RefCounted

enum Shape { POINT, BRUSH, BOX }
const MAX_TARGETS := 16384

static func resolve(shape: Shape, anchor: Vector3i, tip: Vector3i, radius: int, layers: int) -> Array[Vector3i]:
	var targets: Array[Vector3i] = []
	match shape:
		Shape.POINT:
			targets.append(tip)
		Shape.BRUSH:
			radius = clampi(radius, 1, 12)
			layers = clampi(layers, 1, 8)
			for y in range(1 - layers, 1):
				for z in range(-radius, radius + 1):
					for x in range(-radius, radius + 1):
						if x * x + z * z <= radius * radius:
							targets.append(tip + Vector3i(x, y, z))
		Shape.BOX:
			var low := anchor.min(tip)
			var high := anchor.max(tip)
			var dimensions := high - low + Vector3i.ONE
			if dimensions.x > MAX_TARGETS or dimensions.y > MAX_TARGETS or dimensions.z > MAX_TARGETS:
				return targets
			if dimensions.x * dimensions.y * dimensions.z > MAX_TARGETS:
				return targets
			for y in range(low.y, high.y + 1):
				for z in range(low.z, high.z + 1):
					for x in range(low.x, high.x + 1):
						targets.append(Vector3i(x, y, z))
	return targets
