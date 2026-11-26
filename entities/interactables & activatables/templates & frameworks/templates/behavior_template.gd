extends Node

@export var activatable:Activatable

func _ready() -> void:
	activatable.state_changed.connect(_onStateChange)
	activatable.value_changed.connect(_onValueChange)
	_onStateChange(activatable.state)
	_onValueChange(activatable.value)

func _onStateChange(is_active: bool) -> void:
	return

func _onValueChange(value:float) -> void:
	return
