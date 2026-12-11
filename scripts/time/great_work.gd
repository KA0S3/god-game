class_name GreatWork
extends RefCounted

var plan: BlockTransaction
var accepted := BlockTransaction.new()
var cells: Array[Vector3i]
var status := "running"
var cursor := 0
var elapsed := 0
var duration: int
var conflicts := 0

func _init(edit: BlockTransaction) -> void:
	plan = edit
	cells = edit.after.keys()
	duration = estimate_minutes(cells.size())
	accepted.title = edit.title
	accepted.atomic = edit.atomic

static func estimate_minutes(cell_count: int) -> int:
	return maxi(32, ceili(float(cell_count) / 8))

func advance(operations: WorldOperations) -> void:
	if status != "running":
		return
	elapsed += 1
	if plan.atomic:
		if elapsed < duration:
			return
		if not operations.apply(plan, false).is_empty():
			conflicts = cells.size()
		else:
			for cell in cells:
				accepted.change(cell, plan.before[cell], plan.after[cell])
		cursor = cells.size()
	else:
		var goal := mini(cells.size(), floori(float(elapsed) * cells.size() / duration))
		var changes: Dictionary[Vector3i, int]
		for index in range(cursor, goal):
			var cell := cells[index]
			if operations.validate_cell(cell, plan.before, plan.after).is_empty():
				changes[cell] = plan.after[cell]
				accepted.change(cell, plan.before[cell], plan.after[cell])
			else:
				conflicts += 1
		cursor = goal
		operations.world.apply_cells(changes)
	if cursor == cells.size():
		status = "complete"
		operations.record(accepted)

func cancel(operations: WorldOperations) -> void:
	if status in ["running", "paused"]:
		status = "cancelled"
		operations.record(accepted)

func snapshot() -> Dictionary:
	return {"title": plan.title, "before": plan.before, "after": plan.after, "guards": plan.guards,
		"atomic": plan.atomic, "cells": cells, "applied": accepted.after.keys(), "cursor": cursor,
		"elapsed": elapsed, "duration": duration, "conflicts": conflicts, "status": status}

static func restore(value: Variant, world: WorldData, catalog: BlockCatalog) -> GreatWork:
	if typeof(value) != TYPE_DICTIONARY:
		return null
	var data: Dictionary = value
	var fields := {"title": TYPE_STRING, "before": TYPE_DICTIONARY, "after": TYPE_DICTIONARY,
		"guards": TYPE_DICTIONARY, "atomic": TYPE_BOOL, "cells": TYPE_ARRAY, "applied": TYPE_ARRAY,
		"cursor": TYPE_INT, "elapsed": TYPE_INT, "duration": TYPE_INT, "conflicts": TYPE_INT,
		"status": TYPE_STRING}
	for key in fields:
		if typeof(data.get(key)) != fields[key]:
			return null
	var edit := BlockTransaction.new()
	edit.title = data.title
	edit.atomic = data.atomic
	if data.before.size() != data.cells.size() or data.after.size() != data.cells.size():
		return null
	if data.cells.is_empty() or data.cells.size() > BlockSelection.MAX_TARGETS * 2:
		return null
	for cell in data.cells:
		if typeof(cell) != TYPE_VECTOR3I or not world.contains(cell) or edit.after.has(cell):
			return null
		var before: Variant = data.before.get(cell)
		var after: Variant = data.after.get(cell)
		if typeof(before) != TYPE_INT or typeof(after) != TYPE_INT:
			return null
		if not catalog.knows(before) or not catalog.knows(after) or before == after:
			return null
		edit.change(cell, before, after)
	if data.guards.size() > BlockSelection.MAX_TARGETS:
		return null
	for cell in data.guards:
		if typeof(cell) != TYPE_VECTOR3I or not world.contains(cell) or typeof(data.guards[cell]) != TYPE_INT or not catalog.knows(data.guards[cell]):
			return null
		edit.guards[cell] = data.guards[cell]
	var work := GreatWork.new(edit)
	if data.duration != work.duration or not data.status in ["running", "paused", "complete", "cancelled"]:
		return null
	if data.elapsed < 0 or data.elapsed > work.duration or data.cursor < 0 or data.cursor > work.cells.size():
		return null
	var prefix: Dictionary[Vector3i, bool]
	for index in data.cursor:
		prefix[work.cells[index]] = true
	for cell in data.applied:
		if typeof(cell) != TYPE_VECTOR3I or not prefix.has(cell) or work.accepted.after.has(cell):
			return null
		work.accepted.change(cell, edit.before[cell], edit.after[cell])
	if data.conflicts < 0 or work.accepted.after.size() + data.conflicts != data.cursor:
		return null
	if (data.status == "complete") != (data.cursor == work.cells.size()):
		return null
	work.cursor = data.cursor
	work.elapsed = data.elapsed
	work.conflicts = data.conflicts
	work.status = data.status
	return work
