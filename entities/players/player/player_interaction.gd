extends Node
@export var player:RigidBody3D
## player_interaction includes everything pertaining to the player's ability to interact with interactables.

### adjustables ###

var interactReach:float = 1.9			# (def: 1.9) the maximum distance from which the player can interact with an interactable (in meters)
var interactReachHoldCoef:float = 1.25	# (def: 1.5) the coefficient of interactReach that the player can travel from a held interaction before it is considered out of range and automatically released.
var interactAssistCoef:float = 0.070	# (def: 0.028) the coeffiecient that dictates the size of the player's shapecast interaction assister

### intermediaries ###

var active_interactable:Interactable
var active_interaction_point:Vector3
var out_of_range:bool

#########################################################################################################################################

func try_interact() -> void:
	if ACTIONS.just_pressed(&"interact"):
		if not is_instance_valid(active_interactable):
			active_interactable = _find_interactable()
			if is_instance_valid(active_interactable):
				active_interactable.initiate_interaction(player,active_interaction_point)
				if active_interactable is Manipulatable and active_interactable.interacting:
					%mouselook.mouseState = %mouselook.MOUSE_STATE.INTERACT
	
	if ACTIONS.interact:
		out_of_range = %interactRay.global_position.distance_to(active_interaction_point) > (interactReach * interactReachHoldCoef)
		if is_instance_valid(active_interactable):
			active_interactable.update_interaction(%mouselook.mouse_delta)
	
	if ACTIONS.just_released(&"interact") or not ACTIONS.interact or out_of_range:
		if is_instance_valid(active_interactable):
			if active_interactable is Manipulatable:
				%mouselook.mouseState = %mouselook.MOUSE_STATE.LOOK
			active_interactable.terminate_interaction()
		active_interactable = null
		active_interaction_point = Vector3.ZERO
	
	return

func _find_interactable() -> Interactable:
	var target:Interactable
	if %interactRay.is_colliding(): # first, check the raycast
		var node := %interactRay.get_collider() as Node # get the node the raycast is colliding with
		while node != null:
			if node is Interactable: # check if it's an interactable
				target = node
				active_interaction_point = %interactRay.get_collision_point()
				break
			node = node.get_parent() # if it isn't, go one node up the tree and check again.
	
	if target == null: # if the raycast fails to produce a valid target, check the shapecast
		for collision in range(%interactShape.get_collision_count()):
			var node := %interactShape.get_collider(collision) as Node # get the node the shapecast is colliding with
			while node != null:
				if node is Interactable: # check if it's an interactable
					target = node
					active_interaction_point = %interactShape.get_collision_point(collision)
					break
				node = node.get_parent() # if it isn't, go one node up the tree and check again.
			if target != null:
				break
	return target
