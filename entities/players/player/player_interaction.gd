extends Node
@export var player:RigidBody3D

### adjustables ###

var interactReach:float = 1.9			# (def: 1.9) the maximum distance from which the player can interact with an interactable (in meters)
var interactReachHoldCoef:float = 1.5	# (def: 1.5) the coefficient of interactReach that the player can travel from a held interaction before it is considered out of range and automatically released.
var interactAssistCoef:float = 0.040	# (def: 0.028) the coeffiecient that dictates the size of the player's shapecast interaction assister

### intermediaries ###

var active_interactable:Interactable
var active_interaction_point:Vector3
var active_manipulatable:Manipulatable
var manipulatable_interact_point:Vector3

#########################################################################################################################################

func try_interact() -> void:
	if ACTIONS.interact:
		# if there's somehow still an active interactable when starting a new interaction, release it.
		if is_instance_valid(active_interactable):
			active_interactable.interacted.emit(false,player,active_interaction_point)
		active_interactable = null
		active_manipulatable = null
		active_interaction_point = Vector3.ZERO
		manipulatable_interact_point = Vector3.ZERO
		%mouselook.mouseState = %mouselook.MOUSE_STATE.LOOK
		# locate the new interaction target and attempt to interact with it.
		active_interactable = _get_interaction_target()
		if active_interactable != null:
			active_interactable.interacted.emit(true,player,active_interaction_point)
			# if the interaction is supposed to grab your mouse (chiefly, levers and doors), do it now
			if active_interactable.grabs_mouse:
				%mouselook.mouseState = %mouselook.MOUSE_STATE.INTERACT
				active_manipulatable = _find_manipulatable(active_interactable)
	
	var out_of_range:bool = false
	if is_instance_valid(active_interactable) and active_interactable.behavior == Interactable.BEHAVIOR.HOLD:
		var hold_reach:float = interactReach * interactReachHoldCoef
		out_of_range = %interactRay.global_position.distance_to(active_interaction_point) > hold_reach
	
	if not ACTIONS.interact_held or out_of_range or not is_instance_valid(active_interactable):
		# release the interaction once the player lets go of interact or travels too far from the interactable.
		if is_instance_valid(active_interactable):
			active_interactable.interacted.emit(false,player,active_interaction_point)
		active_interactable = null
		active_manipulatable = null
		active_interaction_point = Vector3.ZERO
		manipulatable_interact_point = Vector3.ZERO
		%mouselook.mouseState = %mouselook.MOUSE_STATE.LOOK
	elif active_interactable.grabs_mouse:
		# if the interaction is supposed to capture mouse movement, send the data over as long as the grab is still valid.
		active_interactable.while_held.emit(player,active_interactable,active_interaction_point,%mouselook.mouse_delta)
		if is_instance_valid(active_manipulatable):
			manipulatable_interact_point = active_manipulatable.get_grab_point_world()

func _get_interaction_target() -> Interactable:
	var target := _find_interactable(%interactRay.get_collider())
	if target != null:
		active_interaction_point = %interactRay.get_collision_point()
		return target
	
	for collision in range(%interactShape.get_collision_count()):
		target = _find_interactable(%interactShape.get_collider(collision))
		if target != null:
			active_interaction_point = %interactShape.get_collision_point(collision)
			return target
	return null

func _find_interactable(collider: Object) -> Interactable:
	var node := collider as Node
	while node != null:
		if node is Interactable:
			return node
		node = node.get_parent()
	return null

func _find_manipulatable(interactable:Interactable) -> Manipulatable:
	if interactable is Manipulatable:
		return interactable
	for child in interactable.get_children():
		if child is Manipulatable:
			return child
	return null
