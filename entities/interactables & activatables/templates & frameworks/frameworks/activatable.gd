extends Node3D
class_name Activatable

signal activated(player:Node,interactable:Interactable,interact_point:Vector3)
signal deactivated(player:Node,interactable:Interactable,interact_point:Vector3)
signal while_held(player:Node,interactable:Interactable,interact_point:Vector3,mouse_delta:Vector2)

@export var scripts:Array[Node]

var is_active:bool = false

func _ready() -> void:
	activated.connect(_onActivate)
	deactivated.connect(_onDeactivate)
	while_held.connect(_whileHeld)
	return

func _onActivate(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	is_active = true
	for script in scripts:
		if is_instance_valid(script) and script.has_signal("activated"):
			script.activated.emit(player,interactable,interact_point)
	return

func _onDeactivate(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	is_active = false
	for script in scripts:
		if is_instance_valid(script) and script.has_signal("deactivated"):
			script.deactivated.emit(player,interactable,interact_point)
	return

func _whileHeld(player:Node,interactable:Interactable,interact_point:Vector3,mouse_delta:Vector2) -> void:
	for script in scripts:
		if is_instance_valid(script) and script.has_signal("while_held"):
			script.while_held.emit(player,interactable,interact_point,mouse_delta)
	return
