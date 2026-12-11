class_name WorldHud
extends CanvasLayer

signal changed
signal action_requested(action: StringName)

const INK := Color("#e8e5d4")
const MUTED := Color("#aebdb4")
const GOLD := Color("#edce94")
const PANEL := Color(0.053, 0.083, 0.093, 0.93)

var verb := WorldOperations.Verb.CREATE
var shape := BlockSelection.Shape.POINT
var material: int = BlockCatalog.STONE
var radius := 2
var layers := 1
var effect: EffectDefinition
var _effects: Array[EffectDefinition]
var _tool: OptionButton
var _selection: OptionButton
var _materials: OptionButton
var _domain: OptionButton
var _radius: SpinBox
var _layers: SpinBox
var _time: Label
var _target: Label
var _notice: Label
var _work: Label
var _confirm: Button
var _meditate: Button
var _cancel: Button
var _bar: ProgressBar
var _root: Control

func build(catalog: BlockCatalog, domains: Array[DomainDefinition]) -> void:
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var title_panel := _panel_at(Vector2(22, 22), Vector2(285, 0))
	var title := _label(title_panel, "THE UNREMEMBERED", 23, GOLD)
	title.add_theme_constant_override("outline_size", 2)
	_label(title_panel, "STARFALL BASIN", 13, MUTED)
	_time = _label(title_panel, "", 16, INK)
	var actions := HBoxContainer.new()
	title_panel.add_child(actions)
	_button(actions, "Save", &"save")
	_button(actions, "Load", &"load")
	_button(actions, "Time", &"pause")
	_button(actions, "Speed", &"speed")

	var control_panel := _panel_at(Vector2(-22, 22), Vector2(248, 0), Control.PRESET_TOP_RIGHT)
	_label(control_panel, "Shape the world", 20, GOLD)
	_tool = _choice(control_panel, "Operation")
	for index in WorldOperations.TITLES.size():
		_tool.add_item("%d  %s" % [index + 1, WorldOperations.TITLES[index]], index)
	_tool.item_selected.connect(func(index: int) -> void: select_verb(index))
	_selection = _choice(control_panel, "Selection")
	for name_text in ["Point", "Brush", "Box"]:
		_selection.add_item(name_text)
	_selection.item_selected.connect(func(index: int) -> void: select_shape(index))
	_materials = _choice(control_panel, "Material")
	for block in catalog.blocks:
		_materials.add_item(block.title, block.id)
	_materials.select(_materials.get_item_index(material))
	_materials.item_selected.connect(func(index: int) -> void:
		material = _materials.get_item_id(index)
		changed.emit())
	_domain = _choice(control_panel, "Domain effect")
	for domain in domains:
		for rule in domain.effects:
			_domain.add_item("%s · %s" % [domain.title, rule.title])
			_effects.append(rule)
	if not _effects.is_empty():
		effect = _effects[0]
	_domain.item_selected.connect(func(index: int) -> void:
		effect = _effects[index]
		changed.emit())
	_radius = _number(control_panel, "Brush radius", 12, radius)
	_radius.value_changed.connect(func(value: float) -> void:
		radius = int(value)
		changed.emit())
	_layers = _number(control_panel, "Brush depth", 8, layers)
	_layers.value_changed.connect(func(value: float) -> void:
		layers = int(value)
		changed.emit())
	_target = _label(control_panel, "", 14, MUTED)
	_target.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var footer := _panel_at(Vector2(22, -22), Vector2(472, 0), Control.PRESET_BOTTOM_LEFT)
	_notice = _label(footer, "The star fell here. The basin is yours to shape.", 17, INK)
	_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(footer, "WASD  Walk   Space  Jump   F  Fly   Wheel  Zoom", 14, MUTED)
	_label(footer, "Tab  Selection   Esc  Clear   Ctrl+Z  Undo   Ctrl+Y  Redo", 14, MUTED)

	var project_panel := _panel_at(Vector2(-22, -22), Vector2(335, 0), Control.PRESET_BOTTOM_RIGHT)
	_work = _label(project_panel, "", 15, INK)
	_work.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bar = ProgressBar.new()
	_bar.custom_minimum_size.y = 7
	_bar.show_percentage = false
	project_panel.add_child(_bar)
	var work_actions := HBoxContainer.new()
	project_panel.add_child(work_actions)
	_confirm = _button(work_actions, "Begin work", &"confirm")
	_meditate = _button(work_actions, "Meditate", &"meditate")
	_cancel = _button(work_actions, "Cancel", &"cancel_work")
	show_work(null, null, false)
	_update_options()

func select_verb(index: int) -> void:
	verb = index as WorldOperations.Verb
	_tool.select(index)
	_update_options()
	changed.emit()

func select_shape(index: int) -> void:
	shape = index as BlockSelection.Shape
	_selection.select(index)
	_update_options()
	changed.emit()

func point_is_over_ui() -> bool:
	var hovered := _root.get_viewport().gui_get_hovered_control()
	return hovered != null and _root.is_ancestor_of(hovered)

func show_time(clock: WorldClock, flying: bool) -> void:
	var pace := "Paused" if clock.speed == 0 else "×%d" % clock.speed
	_time.text = "%s\n%s · %s" % [clock.display(), pace, "Flight" if flying else "On foot"]

func show_target(message: String) -> void:
	_target.text = message

func show_notice(message: String) -> void:
	_notice.text = message

func show_work(work: GreatWork, pending: BlockTransaction, meditating: bool) -> void:
	var active := work != null and work.status in ["running", "paused"]
	_work.get_parent().get_parent().visible = pending != null or work != null
	_confirm.visible = pending != null
	_meditate.visible = active
	_cancel.visible = active
	_bar.visible = pending == null and work != null
	if pending != null:
		var minutes := GreatWork.estimate_minutes(pending.after.size())
		_work.text = "%s · %d changes · %d world minutes" % [pending.title, pending.after.size(), minutes]
	elif work != null:
		_work.text = "%s · %s · %d/%d resolved" % [work.plan.title, work.status.capitalize(), work.cursor, work.cells.size()]
		if work.conflicts > 0:
			_work.text += " · %d skipped" % work.conflicts
		_bar.max_value = work.duration
		_bar.value = work.elapsed
	_meditate.text = "Wake" if meditating else "Resume"

func _update_options() -> void:
	_domain.get_parent().visible = verb == WorldOperations.Verb.INFUSE
	_materials.get_parent().visible = verb in [WorldOperations.Verb.CREATE, WorldOperations.Verb.REPLACE, WorldOperations.Verb.RAISE]
	_radius.get_parent().visible = shape == BlockSelection.Shape.BRUSH
	_layers.get_parent().visible = shape == BlockSelection.Shape.BRUSH

func _panel_at(offset: Vector2, minimum: Vector2, preset := Control.PRESET_TOP_LEFT) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = minimum
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN if offset.x < 0 else Control.GROW_DIRECTION_END
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN if offset.y < 0 else Control.GROW_DIRECTION_END
	var frame := StyleBoxFlat.new()
	frame.bg_color = PANEL
	frame.border_color = Color("#43625f")
	frame.set_border_width_all(1)
	frame.set_corner_radius_all(9)
	frame.content_margin_left = 15
	frame.content_margin_right = 15
	frame.content_margin_top = 12
	frame.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", frame)
	_root.add_child(panel)
	panel.set_anchors_and_offsets_preset(preset)
	panel.position += offset
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	panel.add_child(column)
	return column

func _row(parent: VBoxContainer, title: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var label := _label(row, title, 14, MUTED)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return row

func _choice(parent: VBoxContainer, title: String) -> OptionButton:
	var container := VBoxContainer.new()
	container.add_theme_constant_override("separation", 3)
	parent.add_child(container)
	_label(container, title, 13, MUTED)
	var widget := OptionButton.new()
	widget.focus_mode = Control.FOCUS_NONE
	container.add_child(widget)
	return widget

func _number(parent: VBoxContainer, title: String, maximum: int, initial: int) -> SpinBox:
	var row := _row(parent, title)
	var widget := SpinBox.new()
	widget.min_value = 1
	widget.max_value = maximum
	widget.value = initial
	row.add_child(widget)
	return widget

func _button(parent: Container, title: String, action: StringName) -> Button:
	var button := Button.new()
	button.text = title
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(func() -> void: action_requested.emit(action))
	parent.add_child(button)
	return button

func _label(parent: Container, value: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label
