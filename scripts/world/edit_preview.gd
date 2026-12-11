class_name EditPreview
extends MeshInstance3D

const MAX_OUTLINES := 220
var _lines := ImmediateMesh.new()
var _ink := StandardMaterial3D.new()

func _ready() -> void:
	mesh = _lines
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ink.no_depth_test = true
	_ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ink.render_priority = 8

func show_cells(cells: Array[Vector3i], color: Color) -> void:
	_lines.clear_surfaces()
	if cells.is_empty():
		return
	_ink.albedo_color = color
	_lines.surface_begin(Mesh.PRIMITIVE_LINES, _ink)
	if cells.size() <= MAX_OUTLINES:
		for cell in cells:
			_outline(Vector3(cell), Vector3(cell + Vector3i.ONE))
	else:
		var low := cells[0]
		var high := cells[0]
		for cell in cells:
			low = low.min(cell)
			high = high.max(cell)
		_outline(Vector3(low), Vector3(high + Vector3i.ONE))
	_lines.surface_end()

func _outline(low: Vector3, high: Vector3) -> void:
	low -= Vector3.ONE * 0.007
	high += Vector3.ONE * 0.007
	for axis in 3:
		var a := (axis + 1) % 3
		var b := (axis + 2) % 3
		for side_a in 2:
			for side_b in 2:
				var start := low
				start[a] = high[a] if side_a else low[a]
				start[b] = high[b] if side_b else low[b]
				var finish := start
				finish[axis] = high[axis]
				_lines.surface_add_vertex(start)
				_lines.surface_add_vertex(finish)
