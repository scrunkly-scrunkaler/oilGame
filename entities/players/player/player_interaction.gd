extends Node
@export var player:RigidBody3D

### adjustables ###

var interactReach:float = 1.9			# (def: 1.9) the maximum distance from which the player can interact with an interactable (in meters)
var interactReachHoldCoef:float = 1.5	# (def: 1.5) the coefficient of interactReach that the player can travel from a held interaction before it is considered out of range and automatically released.
var interactAssistCoef:float = 0.028	# (def: 0.028) the coeffiecient that dictates the size of the player's shapecast interaction assister

### intermediaries ###

var active_interactable:Interactable
var active_interaction_point:Vector3

#########################################################################################################################################

func try_interact() -> void:
	if ACTIONS.interact:
		# if there's somehow still an active interactable when starting a new interaction, release it.
		if is_instance_valid(active_interactable):
			active_interactable.interact(false)
		# locate the new interaction target and attempt to interact with it.
		active_interactable = _get_interaction_target()
		if active_interactable != null:
			active_interactable.interact()

	var out_of_range:bool = false
	if is_instance_valid(active_interactable) and active_interactable.behavior == Interactable.BEHAVIOR.HOLD:
		var hold_reach:float = interactReach * interactReachHoldCoef
		out_of_range = %interactRay.global_position.distance_to(active_interaction_point) > hold_reach

	if not ACTIONS.interact_held or out_of_range:
		# release the interaction once the player lets go of interact or travels too far from the interactable.
		if is_instance_valid(active_interactable):
			active_interactable.interact(false)
		active_interactable = null

func _get_interaction_target() -> Interactable:
	var ray_cast:RayCast3D = %interactRay
	var target := _find_interactable(ray_cast.get_collider())
	if target != null:
		active_interaction_point = ray_cast.get_collision_point()
		return target

	var shape_cast: ShapeCast3D = %interactShape
	for collision in range(shape_cast.get_collision_count()):
		target = _find_interactable(shape_cast.get_collider(collision))
		if target != null:
			active_interaction_point = shape_cast.get_collision_point(collision)
			return target

	return null

func _find_interactable(collider: Object) -> Interactable:
	var node := collider as Node
	while node != null:
		if node is Interactable:
			return node
		node = node.get_parent()
	return null
