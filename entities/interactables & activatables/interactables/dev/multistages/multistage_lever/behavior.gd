extends Node

@export var activatable:Activatable
@export var pivot:Node3D
@export var span:int = -180
@export var speed:int = 10

var targetAngle:float = 0.0

func _ready() -> void:
	activatable.state_changed.connect(_onStateChange)
	activatable.value_changed.connect(_onValueChange)
	_onStateChange(activatable.state)
	_onValueChange(activatable.value)

func _physics_process(delta:float) -> void:
	var currentAngle:float = pivot.rotation_degrees.x
	var threshold:float = targetAngle - signf(targetAngle - currentAngle) * 2
	if currentAngle != targetAngle:
		pivot.rotation_degrees.x = mathUtils.lerp_toward(currentAngle,targetAngle,speed*delta,threshold)
	return

func _onStateChange(is_active: bool) -> void:
	return

func _onValueChange(value:float) -> void:
	var travel:float = inverse_lerp(activatable.min_value,activatable.max_value,value)
	targetAngle = lerp(0,span,travel)
	return
