class_name BlockTransaction
extends RefCounted

var title: String
var error := ""
var before: Dictionary[Vector3i, int]
var after: Dictionary[Vector3i, int]
var guards: Dictionary[Vector3i, int]
var atomic := false

func change(cell: Vector3i, old_id: int, new_id: int) -> void:
	if old_id == new_id:
		before.erase(cell)
		after.erase(cell)
	else:
		before[cell] = old_id
		after[cell] = new_id
