extends Node

signal activated(player:Node,interactable:Interactable,interact_point:Vector3)
signal deactivated(player:Node,interactable:Interactable,interact_point:Vector3)
signal while_held(player:Node,interactable:Interactable,interact_point:Vector3,mouse_delta:Vector2)

@export var manipulatable:Manipulatable
@export var material:Material

func _ready() -> void:
	activated.connect(_onActivated)
	deactivated.connect(_onDeactivated)
	while_held.connect(_whileHeld)
	return

func _onActivated(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	if is_instance_valid(manipulatable):
		manipulatable.locked = true
	%button.set_surface_override_material(0, material)
	return

func _onDeactivated(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	if is_instance_valid(manipulatable):
		manipulatable.locked = false
	%button.set_surface_override_material(0, null)
	return

func _whileHeld(player:Node,interactable:Interactable,interact_point:Vector3,mouse_delta:Vector2) -> void:
	return
