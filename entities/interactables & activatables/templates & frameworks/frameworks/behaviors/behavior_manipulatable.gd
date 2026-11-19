extends Node

signal activated(player:Node,interactable:Interactable,interact_point:Vector3)
signal deactivated(player:Node,interactable:Interactable,interact_point:Vector3)
signal while_held(player:Node,interactable:Interactable,interact_point:Vector3,mouse_delta:Vector2)

enum MOTION_TYPE {
	ROTATION_ONEAXIS,		# doors, levers, dials, wheels, cranks, etc
	ROTATION_TWOAXIS,		# joysticks
	LINEAR,					# drawers, sliders
}
@export var motionType:MOTION_TYPE = MOTION_TYPE.ROTATION_ONEAXIS
@export var moving_body:RigidBody3D
@export var joint:Joint3D

var grab_point_local:Vector3
var plane_normal_sign:float = 1.0

func _ready() -> void:
	activated.connect(_onActivated)
	deactivated.connect(_onDeactivated)
	while_held.connect(_whileHeld)
	return

func _onActivated(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	grab_point_local = moving_body.to_local(interact_point)
	var headEyes:Node3D = player.get_node("%headEyes")
	var axis:Vector3 = joint.global_basis.z.normalized()
	var alignment:float = axis.dot(headEyes.global_basis.z)
	if is_zero_approx(alignment):
		alignment = axis.dot(headEyes.global_basis.y)
	plane_normal_sign = -1.0 if alignment < 0.0 else 1.0
	return

func _onDeactivated(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	return

func _whileHeld(player:Node,interactable:Interactable,interact_point:Vector3,mouse_delta:Vector2) -> void:
	var grab_point_world:Vector3 = moving_body.to_global(grab_point_local)
	var headEyes:Node3D = player.get_node("%headEyes")
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			var axis:Vector3 = joint.global_basis.z.normalized()
			var offset_radial:Vector3 = grab_point_world - joint.global_position
			var direction_radial:Vector3 = offset_radial.slide(axis).normalized()
			var direction_swing:Vector3 = axis.cross(direction_radial)
			
			var relative_forward:Vector3 = -headEyes.global_basis.z
			var relative_right:Vector3 = headEyes.global_basis.x
			var relative_up:Vector3 = headEyes.global_basis.y
			var movement_relative_camera:Vector3 = (relative_right * mouse_delta.x - relative_up * mouse_delta.y)
			
			var view_normal:Vector3 = headEyes.global_basis.z.normalized()
			var plane_normal:Vector3 = axis * plane_normal_sign
			var plane_rotation:Quaternion = Quaternion(view_normal, plane_normal)
			var movement_relative_plane:Vector3 = plane_rotation * movement_relative_camera
			var raw_turn_magnitude:float = movement_relative_plane.dot(direction_swing)
			if not is_zero_approx(raw_turn_magnitude):
				moving_body.sleeping = false
				var torque = -axis * raw_turn_magnitude * SETTINGS.interaction_sensitivity
				moving_body.apply_torque_impulse(torque)
		MOTION_TYPE.ROTATION_TWOAXIS:
			pass
		MOTION_TYPE.LINEAR:
			pass
	return

func _physics_process(delta:float) -> void:
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			pass
		MOTION_TYPE.ROTATION_TWOAXIS:
			pass
		MOTION_TYPE.LINEAR:
			pass
	return

### HELPER FUNCTIONS ###
