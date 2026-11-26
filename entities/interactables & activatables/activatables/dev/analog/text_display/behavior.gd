extends Node

@export var activatable:Activatable
@export var number_label:Label

func _ready() -> void:
	activatable.state_changed.connect(_onStateChange)
	activatable.value_changed.connect(_onValueChange)
	_onStateChange(activatable.state)
	_onValueChange(activatable.value)

func _onStateChange(is_active: bool) -> void:
	return

func _onValueChange(value:float) -> void:
	number_label.text = "%.2f" % value
	return
