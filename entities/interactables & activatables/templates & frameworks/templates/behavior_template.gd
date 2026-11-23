extends Node

@export var activatable:Activatable
@export var mesh:MeshInstance3D
@export var material:Material


func _ready() -> void:
	activatable.state_changed.connect(_onStateChange)
	activatable.value_changed.connect(_onValueChange)
	_onStateChange(activatable.state)
	_onValueChange(activatable.value)


func _onStateChange(is_active: bool) -> void:
	mesh.set_surface_override_material(0,material if is_active else null)
	return

func _onValueChange(value:float) -> void:
	return
