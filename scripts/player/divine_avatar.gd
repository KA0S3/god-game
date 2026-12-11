class_name DivineAvatar
extends CharacterBody3D

const BODY_RADIUS := 0.29
const BODY_HALF := 0.86

var camera: Camera3D
var world_bounds: AABB
var flight := false
var meditating := false
var _figure: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _gait := 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = ChunkRenderer.TERRAIN_LAYER
	floor_snap_length = 0.38
	var capsule := CapsuleShape3D.new()
	capsule.height = BODY_HALF * 2.0
	capsule.radius = BODY_RADIUS
	var collider := CollisionShape3D.new()
	collider.shape = capsule
	add_child(collider)
	_build_figure()

func contains_cell(cell: Vector3i) -> bool:
	var region := AABB(global_position - Vector3(BODY_RADIUS, BODY_HALF, BODY_RADIUS) + Vector3.ONE * 0.03,
		Vector3(BODY_RADIUS, BODY_HALF, BODY_RADIUS) * 2.0 - Vector3.ONE * 0.06)
	return region.intersects(AABB(Vector3(cell), Vector3.ONE))

func _physics_process(delta: float) -> void:
	if camera == null:
		return
	var controls := Vector2.ZERO if meditating else Input.get_vector("walk_left", "walk_right", "walk_up", "walk_down")
	var forward := -camera.global_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var travel := camera.global_basis.x * controls.x - forward * controls.y
	var speed := 8.0 if flight else 5.2
	velocity.x = move_toward(velocity.x, travel.x * speed, 35.0 * delta)
	velocity.z = move_toward(velocity.z, travel.z * speed, 35.0 * delta)
	if flight:
		var lift := 0.0 if meditating else Input.get_axis("descend", "jump")
		velocity.y = move_toward(velocity.y, lift * 5.0, 28.0 * delta)
	elif is_on_floor():
		velocity.y = 6.2 if not meditating and Input.is_action_just_pressed("jump") else 0.0
	else:
		velocity.y -= 17.0 * delta
	move_and_slide()
	position.x = clampf(position.x, world_bounds.position.x + BODY_RADIUS, world_bounds.end.x - BODY_RADIUS)
	position.z = clampf(position.z, world_bounds.position.z + BODY_RADIUS, world_bounds.end.z - BODY_RADIUS)
	if flight and position.y > world_bounds.end.y + 7.0:
		position.y = world_bounds.end.y + 7.0
	if travel.length_squared() > 0.02:
		var heading := atan2(travel.x, travel.z)
		_figure.rotation.y = lerp_angle(_figure.rotation.y, heading, minf(1.0, delta * 14.0))
		_gait += delta * 12.0
	var swing := sin(_gait) * 0.42 if travel.length_squared() > 0.02 and is_on_floor() and not flight else 0.0
	_left_leg.rotation.x = lerpf(_left_leg.rotation.x, swing, minf(1.0, delta * 12.0))
	_right_leg.rotation.x = -_left_leg.rotation.x

func _build_figure() -> void:
	_figure = Node3D.new()
	add_child(_figure)
	var linen := Color("#f2dbc1")
	var gold := Color("#d9a66f")
	var teal := Color("#326a68")
	_piece(_figure, Vector3(0, 0.41, 0), Vector3(0.52, 0.53, 0.33), linen)
	_piece(_figure, Vector3(0, 0.1, -0.19), Vector3(0.48, 0.91, 0.11), teal)
	_piece(_figure, Vector3(0, 0.07, 0), Vector3(0.54, 0.1, 0.35), gold)
	_piece(_figure, Vector3(0, 0.81, 0.02), Vector3(0.36, 0.34, 0.34), linen)
	_piece(_figure, Vector3(0, 0.87, 0.198), Vector3(0.25, 0.07, 0.025), teal)
	for side in [-1, 1]:
		_piece(_figure, Vector3(side * 0.35, 0.28, 0), Vector3(0.15, 0.5, 0.19), gold)
	_left_leg = _leg(-0.13, teal)
	_right_leg = _leg(0.13, teal)
	var marker := Label3D.new()
	marker.text = "◆"
	marker.font_size = 34
	marker.pixel_size = 0.009
	marker.modulate = Color("#f5dab0")
	marker.outline_modulate = Color("#3c443d")
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	marker.no_depth_test = true
	marker.position.y = 1.31
	add_child(marker)

func _leg(x: float, color: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = Vector3(x, -0.06, 0)
	_figure.add_child(pivot)
	_piece(pivot, Vector3(0, -0.38, 0), Vector3(0.21, 0.73, 0.22), color)
	return pivot

func _piece(parent: Node3D, offset: Vector3, size: Vector3, color: Color) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.8
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = offset
	parent.add_child(instance)
