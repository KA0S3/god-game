class_name BlockDefinition
extends Resource

@export var id: int
@export var title: String
@export var color: Color = Color.WHITE
@export var solid: bool = true
@export var opaque: bool = true
@export var tags: PackedStringArray
@export var mesh: Mesh
@export var collision: Shape3D
