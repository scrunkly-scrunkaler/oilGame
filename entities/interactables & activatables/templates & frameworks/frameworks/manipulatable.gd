@tool
extends Interactable
class_name Manipulatable
## "Manipulatables" are a special sect of Interactables that can be physically moved when interacted with. 
## Think doors, levers, dials, cranks, joysticks, drawers, sliding doors... pretty much whatever.
## Manipulatables produce an analog signal that can act as the controls for analog activatables, like the position of a 
## gantry crane, or the throttle of a vehicle.

enum MOTION_TYPE {
	ROTATION_ONEAXIS,		# doors, levers, dials, wheels, cranks, etc
	ROTATION_TWOAXIS,		# joysticks
	LINEAR,					# drawers, throttles, sliding doors, etc
}
@export_group("Core (required for all manipulatables)")
@export var motionType:MOTION_TYPE:
	set(value):
		motionType = value
		grabs_mouse = true
		behavior = BEHAVIOR.HOLD
@export var moving_body:RigidBody3D
@export var joint:Joint3D

@export_group("Optionals")
@export_subgroup("Continuous Rotation")
@export_range(0,6,1,"or_greater") var continuousRotations:int = 0			# (only used when the manipulatable doesn't have joint limits) how many full rotations before the manipulatable reaches it's end?
@export var continuousClockwise:bool = true		# whether the rotation limit is placed clockwise or counter-clockwise to it's starting position

@export_subgroup("Snapping")
@export var snapping:bool = false				# does this manipulatable use the snapping system?
@export var snap_points:int = 1					# how many snap-points should be placed upon the breadth of it's travel? (these are always evenly spaced)
@export var hard_snap:bool = false				# should the manipulatable lock it's position upon reaching a snap-point?
@export var hard_snap_threshold:float = 1		# how far can a manipulatable travel when locked into a position?
@export var soft_snap:bool = false				# should the manipulatable gravitate towards nearby snap-points?
@export var soft_snap_threshold:float = 10		# how far from a snap-point before it begins gravitating towards it? (angular -> degrees, linear -> meters)
@export var soft_snap_strength:int = 3			# how strong should the gravitational force be?
@export var soft_snap_while_held:bool = false	# should the manipulatable gravitate even while the player is actively interacting with it?

@export_subgroup("Initial State")
@export var locked:bool = false:
	set(value):
		if locked == value:
			return
		locked = value
		if is_node_ready() and not locked and is_hard_snapped:
			_hard_snapping(true)

var grab_point_local:Vector3
var plane_normal_sign:float = 1.0
var travel_bounds_enforced:bool
var travel_lower:float
var travel_upper:float
var travel_swing:float
var travel_breadth:float
var travel_angle_previous:float = 0.0
var travel_angle_accumulated:float = 0.0
var travel_position:Variant # travel_position is a float under the ONEAXIS and LINEAR modes, but a Vector2 under TWOAXIS.
enum TRAVEL_ENDPOINT {NEAR_START, NEAR_END, FREE}
var travel_endpoint:TRAVEL_ENDPOINT = TRAVEL_ENDPOINT.FREE

var initial_basis_body:Basis
var initial_position_body:Vector3
var initial_basis_joint:Basis

var closest_snap:float # the nearest snap-point
var snap_offset:Variant # the offset of the manipulatable towards the nearest snap-point
var snap_distance:float # the distance of the manipulatable from the nearest snap-point

var snap_inertia:bool = false
var snap_inertia_local:Basis
var snap_center_of_mass_local:Vector3
var snap_mass:float

var is_hard_snapped:bool = false

#########################################################################################################################################
### ENGINE CALLBACKS ###
#########################################################################################################################################

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	super._ready()
	grabs_mouse = true
	behavior = BEHAVIOR.HOLD
	
	initial_basis_body = (self.global_basis.inverse() * moving_body.global_basis).orthonormalized()
	initial_basis_joint = (self.global_basis.inverse() * joint.global_basis).orthonormalized()
	initial_position_body = self.to_local(moving_body.global_position)
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			var hinge:HingeJoint3D = joint as HingeJoint3D
			travel_bounds_enforced = hinge.get("angular_limit/enable")
			if travel_bounds_enforced:
				travel_lower = hinge.get("angular_limit/lower")
				travel_upper = hinge.get("angular_limit/upper")
				travel_breadth = travel_upper - travel_lower
			elif continuousRotations > 0:
				travel_breadth = TAU * continuousRotations
			_continuous_rotation_dynamic_limiter()
		MOTION_TYPE.ROTATION_TWOAXIS:
			var cone:ConeTwistJoint3D = joint as ConeTwistJoint3D
			travel_swing = cone.get("swing_span")
			travel_breadth = travel_swing * 2
		MOTION_TYPE.LINEAR:
			var slider:SliderJoint3D = joint as SliderJoint3D
			travel_lower = slider.get("linear_limit/lower_distance")
			travel_upper = slider.get("linear_limit/upper_distance")
			travel_breadth = travel_upper - travel_lower
	return

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	_update_travel_position()
	if snapping and snap_points > 0:
		_snapping_handler()
	_update_analog_output()
	return

### HELPER FUNCTIONS ###

func _update_analog_output() -> void: # overwriting from Interactable to support fully analog output from manipulatables.
	if travel_position is float:
		analog_output = snapped(clamp(travel_position,0,1),0.01)
	elif travel_position is Vector2:
		analog_output = travel_position.snapped(Vector2(0.01,0.01)).clamp(Vector2(0,0),Vector2(1,1))
	return

func _update_travel_position() -> void:
	## the "travel position" is the coefficient of the manipulatable's travel along it's travel breadth. So a value of 0 represents
	## that the manipulatable is at the very beginning of it's travel, and a value of 1 represents that it's at the end.
	
	var relative_transform:Transform3D = (self.global_transform.affine_inverse() * moving_body.global_transform)
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			var relative_rotation:Basis = relative_transform.basis.orthonormalized() * initial_basis_body.inverse()
			var direction_initial:Vector3 = initial_basis_joint.x
			var axis:Vector3 = -initial_basis_joint.z
			var direction_current:Vector3 = (relative_rotation * direction_initial).slide(axis).normalized()
			var travel_angle:float = direction_initial.signed_angle_to(direction_current, axis)
			if travel_bounds_enforced:
				if not is_zero_approx(travel_breadth):
					travel_position = (travel_angle - travel_lower) / travel_breadth # joints with limited travel output 0 when at their lower bound, 1 at their upper.
			else:
				var angle_change:float = wrapf(travel_angle - travel_angle_previous, -PI, PI)
				travel_angle_accumulated = travel_angle_accumulated + angle_change if continuousClockwise else travel_angle_accumulated - angle_change
				travel_angle_previous = travel_angle
				_continuous_rotation_dynamic_limiter()
				if continuousRotations == 0:
					travel_position = wrapf(travel_angle_accumulated / TAU, 0.0, 1.0) # joints that rotate without a limit must be measured differently. 0 to 1 according to their angle, wrapping back to 0 after a full circle.
				else:
					travel_position = travel_angle_accumulated / travel_breadth
		MOTION_TYPE.ROTATION_TWOAXIS:
			var relative_rotation:Basis = relative_transform.basis.orthonormalized() * initial_basis_body.inverse()
			var direction_initial:Vector3 = initial_basis_joint.x
			var direction_current:Vector3 = (relative_rotation * direction_initial).normalized()
			var travel_angle:float = direction_initial.angle_to(direction_current)
			var direction_swing:Vector2 = Vector2(direction_current.dot(initial_basis_joint.y), direction_current.dot(initial_basis_joint.z)).normalized()
			if not is_zero_approx(travel_swing):
				travel_position = direction_swing * (travel_angle / travel_swing)
			else:
				travel_position = Vector2.ZERO
		MOTION_TYPE.LINEAR:
			var offset_relative:Vector3 = relative_transform.origin - initial_position_body
			var offset_world:Vector3 = self.global_basis * offset_relative
			var axis:Vector3 = (self.global_basis * initial_basis_joint.x).normalized()
			var travel_distance:float = offset_world.dot(axis)
			if not is_zero_approx(travel_breadth):
				travel_position = (travel_distance - travel_lower) / travel_breadth
	return

func _continuous_rotation_dynamic_limiter(force:bool = false) -> void:
	## ONEAXIS manipulatables include ones that can rotate more than 360°, like a crank or a spool. These require that we
	## dynamically add and remove joint bounds because the hinge itself does not track complete revolutions.
	
	if is_hard_snapped or travel_bounds_enforced or continuousRotations == 0:
		return
	
	var endpoint:TRAVEL_ENDPOINT
	var threshold:float = deg_to_rad(90.0)
	if travel_angle_accumulated <= threshold:
		endpoint = TRAVEL_ENDPOINT.NEAR_START
	elif travel_angle_accumulated >= travel_breadth - threshold:
		endpoint = TRAVEL_ENDPOINT.NEAR_END
	else:
		endpoint = TRAVEL_ENDPOINT.FREE
	
	if endpoint == travel_endpoint and not force: # force restores endpoint limits after releasing a hard snap, even if the state is unchanged.
		return
	
	var hinge:HingeJoint3D = joint as HingeJoint3D
	match endpoint:
		TRAVEL_ENDPOINT.FREE:
			hinge.set("angular_limit/enable", false)
		TRAVEL_ENDPOINT.NEAR_START:
			if continuousClockwise:
				hinge.set("angular_limit/lower", 0)
				hinge.set("angular_limit/upper", PI)
				hinge.set("angular_limit/enable", true)
			else:
				hinge.set("angular_limit/lower", -PI)
				hinge.set("angular_limit/upper", 0)
				hinge.set("angular_limit/enable", true)
		TRAVEL_ENDPOINT.NEAR_END:
			if continuousClockwise:
				hinge.set("angular_limit/lower", -PI)
				hinge.set("angular_limit/upper", 0)
				hinge.set("angular_limit/enable", true)
			else:
				hinge.set("angular_limit/lower", 0)
				hinge.set("angular_limit/upper", PI)
				hinge.set("angular_limit/enable", true)
	travel_endpoint = endpoint

func _snapping_handler() -> void:
	if is_hard_snapped:
		_hard_snapping()
		return
	if not motionType == MOTION_TYPE.ROTATION_TWOAXIS:
		_find_closest_snap()
	_update_snap_offset()
	_soft_snapping()
	if hard_snap:
		_hard_snapping()
	return

func _find_closest_snap() -> void:
	if motionType == MOTION_TYPE.ROTATION_ONEAXIS and not travel_bounds_enforced and continuousRotations == 0:
		closest_snap = wrapf(roundf(travel_position * snap_points) / snap_points, 0.0, 1.0)
	elif snap_points == 1:
		closest_snap = 0.5
	else:
		var snap_interval:float = 1.0 / float(snap_points - 1)
		closest_snap = clampf(roundf(travel_position / snap_interval) * snap_interval, 0.0, 1.0)
	return

func _update_snap_offset() -> void:
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			if not travel_bounds_enforced and continuousRotations == 0:
				snap_offset = wrapf(closest_snap - travel_position, -0.5, 0.5) * TAU
			else:
				snap_offset = (closest_snap - travel_position) * travel_breadth
			if not travel_bounds_enforced and not continuousClockwise:
				snap_offset = -snap_offset
			snap_offset = rad_to_deg(snap_offset)
			snap_distance = absf(snap_offset)
		MOTION_TYPE.ROTATION_TWOAXIS:
			snap_offset = -travel_position * rad_to_deg(travel_swing)
			snap_distance = snap_offset.length()
		MOTION_TYPE.LINEAR:
			snap_offset = (closest_snap - travel_position) * travel_breadth
			snap_distance = absf(snap_offset)
	return

func _soft_snapping() -> void:
	if not soft_snap:
		return
	if is_active and not soft_snap_while_held:
		return
	if snap_distance > soft_snap_threshold or is_zero_approx(snap_distance):
		return
	
	var strength:float = soft_snap_strength
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			var axis:Vector3 = (self.global_basis * -initial_basis_joint.z).normalized()
			var angular_acceleration:Vector3 = axis * deg_to_rad(snap_offset) * strength
			var torque:Vector3 = _get_snap_torque(angular_acceleration)
			if not torque.is_zero_approx():
				moving_body.sleeping = false
				moving_body.apply_torque(torque)
		MOTION_TYPE.ROTATION_TWOAXIS:
			var direction_center:Vector3 = initial_basis_joint.y * snap_offset.x + initial_basis_joint.z * snap_offset.y
			var acceleration_relative:Vector3 = initial_basis_joint.x.cross(direction_center) * deg_to_rad(1.0)
			var angular_acceleration:Vector3 = self.global_basis.orthonormalized() * acceleration_relative * strength
			var torque:Vector3 = _get_snap_torque(angular_acceleration)
			if not torque.is_zero_approx():
				moving_body.sleeping = false
				moving_body.apply_torque(torque)
		MOTION_TYPE.LINEAR:
			var axis:Vector3 = (self.global_basis * initial_basis_joint.x).normalized()
			var acceleration:Vector3 = axis * snap_offset * strength
			var force:Vector3 = acceleration * moving_body.mass
			if not force.is_zero_approx():
				moving_body.sleeping = false
				moving_body.apply_central_force(force)
	return

func _cache_snap_inertia() -> bool:
	var state:PhysicsDirectBodyState3D = PhysicsServer3D.body_get_direct_state(moving_body.get_rid())
	if state == null:
		return false
	
	var inverse_inertia:Basis = state.inverse_inertia_tensor
	if inverse_inertia.determinant() == 0.0:
		return false
	
	var body_rotation:Basis = state.transform.basis.orthonormalized()
	var body_rotation_inverse:Basis = body_rotation.transposed()
	snap_inertia_local = body_rotation_inverse * inverse_inertia.inverse() * body_rotation
	snap_center_of_mass_local = body_rotation_inverse * state.center_of_mass
	snap_mass = moving_body.mass
	snap_inertia = true
	return true

func _get_snap_torque(angular_acceleration:Vector3) -> Vector3:
	if not snap_inertia:
		if not _cache_snap_inertia():
			return Vector3.ZERO
	
	var body_rotation:Basis = moving_body.global_basis.orthonormalized()
	var center_of_mass_world:Vector3 = moving_body.global_position + body_rotation * snap_center_of_mass_local
	var offset:Vector3 = center_of_mass_world - joint.global_position
	var torque_center:Vector3 = body_rotation * (snap_inertia_local * (body_rotation.transposed() * angular_acceleration))
	var torque_pivot:Vector3 = snap_mass * offset.cross(angular_acceleration.cross(offset))
	return torque_center + torque_pivot

func _hard_snapping(release:bool = false) -> void:
	if not release and not is_active and not is_hard_snapped and snap_distance <= hard_snap_threshold:
			match motionType:
				MOTION_TYPE.ROTATION_ONEAXIS:
					var threshold:float = deg_to_rad(hard_snap_threshold)
					var snap_lower:float
					var snap_upper:float
					if travel_bounds_enforced:
						var snap_target:float = lerpf(travel_lower, travel_upper, closest_snap)
						snap_lower = maxf(travel_lower, snap_target - threshold)
						snap_upper = minf(travel_upper, snap_target + threshold)
					else:
						var direction:float = 1.0 if continuousClockwise else -1.0
						var snap_target:float = travel_angle_accumulated * direction + deg_to_rad(snap_offset)
						threshold = minf(threshold, PI)
						snap_lower = snap_target - threshold
						snap_upper = snap_target + threshold
						if continuousRotations > 0:
							snap_lower = maxf(snap_lower, minf(0.0, travel_breadth * direction))
							snap_upper = minf(snap_upper, maxf(0.0, travel_breadth * direction))
						# Shift the whole interval together so snaps across +/-PI retain their full wiggle range.
						var angle_shift:float = wrapf(snap_target, -PI, PI) - snap_target
						snap_lower += angle_shift
						snap_upper += angle_shift
					joint.set("angular_limit/enable", false)
					joint.set("angular_limit/lower", snap_lower)
					joint.set("angular_limit/upper", snap_upper)
					joint.set("angular_limit/enable", true)
					is_hard_snapped = true
					moving_body.sleeping = false
				MOTION_TYPE.ROTATION_TWOAXIS:
					var threshold:float = deg_to_rad(hard_snap_threshold)
					joint.set("swing_span", minf(travel_swing, threshold))
					is_hard_snapped = true
					moving_body.sleeping = false
				MOTION_TYPE.LINEAR:
					var snap_target:float = lerpf(travel_lower, travel_upper, closest_snap)
					var snap_lower:float = maxf(travel_lower, snap_target - hard_snap_threshold)
					var snap_upper:float = minf(travel_upper, snap_target + hard_snap_threshold)
					joint.set("linear_limit/lower_distance", snap_lower)
					joint.set("linear_limit/upper_distance", snap_upper)
					is_hard_snapped = true
					moving_body.sleeping = false
	elif is_hard_snapped and (release or (is_active and not locked)):
		is_hard_snapped = false
		match motionType:
			MOTION_TYPE.ROTATION_ONEAXIS:
				joint.set("angular_limit/enable", false)
				if travel_bounds_enforced:
					joint.set("angular_limit/lower", travel_lower)
					joint.set("angular_limit/upper", travel_upper)
					joint.set("angular_limit/enable", true)
				else:
					_continuous_rotation_dynamic_limiter(true)
			MOTION_TYPE.ROTATION_TWOAXIS:
				joint.set("swing_span", travel_swing)
			MOTION_TYPE.LINEAR:
				joint.set("linear_limit/lower_distance", travel_lower)
				joint.set("linear_limit/upper_distance", travel_upper)
	return

#########################################################################################################################################
### SCRIPT CALLBACKS ###
#########################################################################################################################################

func _onActivate(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	super._onActivate(player,interactable,interact_point)
	if is_hard_snapped:
		_hard_snapping()
	grab_point_local = moving_body.to_local(interact_point)
	var headEyes:Node3D = player.get_node("%headEyes")
	var axis:Vector3 = joint.global_basis.z.normalized()
	if motionType == MOTION_TYPE.ROTATION_TWOAXIS:
		axis = (interact_point - joint.global_position).normalized()
	var view_normal:Vector3 = headEyes.global_basis.z
	var view_up:Vector3 = headEyes.global_basis.y
	if motionType == MOTION_TYPE.ROTATION_ONEAXIS:
		# Choose the plane's side without camera pitch, so looking across the horizon cannot reverse dragging.
		view_up = player.global_basis.y.normalized()
		view_normal = headEyes.global_basis.x.cross(view_up).normalized()
	var alignment:float = axis.dot(view_normal)
	if is_zero_approx(alignment):
		alignment = axis.dot(view_up)
	plane_normal_sign = -1.0 if alignment < 0.0 else 1.0
	return

func _onDeactivate(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	super._onDeactivate(player,interactable,interact_point)
	return

func _whileHeld(player:Node,interactable:Interactable,interact_point:Vector3,mouse_delta:Vector2) -> void:
	super._whileHeld(player,interactable,interact_point,mouse_delta)
	var grab_point_world:Vector3 = moving_body.to_global(grab_point_local)
	var headEyes:Node3D = player.get_node("%headEyes")
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			var axis:Vector3 = joint.global_basis.z.normalized()
			var offset_radial:Vector3 = grab_point_world - joint.global_position
			if offset_radial.is_zero_approx():
				return
			var direction_radial:Vector3 = offset_radial.slide(axis).normalized()
			var direction_swing:Vector3 = axis.cross(direction_radial)
			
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
			var offset_radial:Vector3 = grab_point_world - joint.global_position
			if offset_radial.is_zero_approx():
				return
			var direction_radial:Vector3 = offset_radial.normalized()
			
			var relative_right:Vector3 = headEyes.global_basis.x
			var relative_up:Vector3 = headEyes.global_basis.y
			var movement_relative_camera:Vector3 = (relative_right * mouse_delta.x - relative_up * mouse_delta.y)
			
			var view_normal:Vector3 = headEyes.global_basis.z.normalized()
			var plane_normal:Vector3 = direction_radial * plane_normal_sign
			var plane_rotation:Quaternion = Quaternion(view_normal, plane_normal)
			var movement_relative_plane:Vector3 = plane_rotation * movement_relative_camera
			var raw_turn:Vector3 = direction_radial.cross(movement_relative_plane)
			if not raw_turn.is_zero_approx():
				moving_body.sleeping = false
				var torque = -raw_turn * SETTINGS.interaction_sensitivity
				moving_body.apply_torque_impulse(torque)
		MOTION_TYPE.LINEAR:
			var axis:Vector3 = joint.global_basis.x.normalized()
			var direction_relative:Vector3 = (headEyes.global_position - grab_point_world).normalized()
			var plane_normal:Vector3 = direction_relative.slide(axis)
			if plane_normal.length() < 0.01:
				return
			plane_normal = plane_normal.normalized()
			
			var relative_right:Vector3 = headEyes.global_basis.x
			var relative_up:Vector3 = headEyes.global_basis.y
			var movement_relative_camera:Vector3 = (relative_right * mouse_delta.x - relative_up * mouse_delta.y)
			
			var view_normal:Vector3 = headEyes.global_basis.z.normalized()
			var plane_rotation:Quaternion = Quaternion(view_normal, plane_normal)
			var movement_relative_plane:Vector3 = plane_rotation * movement_relative_camera
			var raw_slide_magnitude:float = movement_relative_plane.dot(axis)
			if not is_zero_approx(raw_slide_magnitude):
				moving_body.sleeping = false
				var force = -axis * raw_slide_magnitude * SETTINGS.interaction_sensitivity
				moving_body.apply_central_impulse(force)
	return

func _initialize_state() -> void: # overwritten from Interactable because manipulatables cannot start inverted.
	_update_travel_position()
	_update_analog_output()
	return

#########################################################################################################################################
### CALLABLES ###
#########################################################################################################################################

func get_grab_point_world() -> Vector3:
	return moving_body.to_global(grab_point_local)
