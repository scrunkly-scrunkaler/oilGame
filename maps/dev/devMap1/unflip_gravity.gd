extends Node

signal activated(player:Node,interactable:Interactable,interact_point:Vector3)
signal deactivated(player:Node,interactable:Interactable,interact_point:Vector3)
signal while_held(player:Node,interactable:Interactable,interact_point:Vector3,mouse_delta:Vector2)

func _ready() -> void:
	activated.connect(_onActivated)
	deactivated.connect(_onDeactivated)
	while_held.connect(_whileHeld)
	return

func _onActivated(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	PhysicsServer3D.area_set_param(
		get_viewport().get_world_3d().space,
		PhysicsServer3D.AREA_PARAM_GRAVITY_VECTOR,
		Vector3.DOWN
	)
	return

func _onDeactivated(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	return

func _whileHeld(player:Node,interactable:Interactable,interact_point:Vector3,mouse_delta:Vector2) -> void:	
	return
