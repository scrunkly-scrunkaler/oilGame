extends Node

@export var activatable:Activatable

func _ready() -> void:
	activatable.state_changed.connect(_onStateChange)
	activatable.value_changed.connect(_onValueChange)
	_onStateChange(activatable.state)
	_onValueChange(activatable.value)


func _onStateChange(state:bool) -> void:
	if not state:
		return
		
	PhysicsServer3D.area_set_param(
		get_viewport().get_world_3d().space,
		PhysicsServer3D.AREA_PARAM_GRAVITY_VECTOR,
		Vector3.DOWN
	)
	return

func _onValueChange(value:float) -> void:
	return
