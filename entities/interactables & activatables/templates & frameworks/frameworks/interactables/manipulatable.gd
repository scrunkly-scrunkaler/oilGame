extends Interactable
class_name Manipulatable
## "Manipulatables" are a special sect of Interactables that can be physically moved when interacted with. 
## Think doors, levers, dials, cranks, joysticks, drawers, sliding doors...
## Manipulatables produce an analog signal that can act as the controls for analog activatables, like the pos of a 
## gantry crane, or the throttle of a vehicle.

enum MOTION_TYPE {
	ROTATION_ONEAXIS,		# doors, levers, dials, wheels, cranks, etc
	ROTATION_TWOAXIS,		# joysticks
	LINEAR,					# drawers, throttles, sliding doors, etc
}
@export var motionType:MOTION_TYPE = MOTION_TYPE.ROTATION_ONEAXIS
@export var moving_body:RigidBody3D
@export var joint:Joint3D

@export_group("Snapping")
@export_range(0,16,1) var snap_points:int = 0 # how many snap-points does the manipulatable have? these are always spaced evenly along it's travel.

@export_group("Soft Snapping")
@export var soft_snapping:bool = false # does the manipulatable "magnetize" to the nearest snap-point?
@export var soft_snap_threshold:float = 45.0 # how close to a snap-point before it begins "magnetizing" (in degrees)?
@export var soft_snap_strength:float = 45.0 # how strongly should it magnetize?
@export var soft_snap_during_interaction:bool = false # does the manipulatable attempt to magnetize even while actively being manipulated?

@export_group("Hard Snapping")
@export var hard_snapping:bool = false # does the manipulatable latch into place upon reaching a snap-point? (only while not being actively manipulated)
@export var hard_snap_threshold:float = 1.5 # how close to a snap-point before the latch engages? also specifies how much play is in the joint while hard-snapped (in degrees).

@export_group("Multi-rotation")
@export var multirotate:bool = false # does the manipulatable make more than one complete rotation? (ROTATION_ONEAXIS only)
@export var clockwise_rotations:float = 1.0 # how many clockwise rotations from it's starting point does it make?
@export var counterclockwise_rotations:float = 1.0 # how many counterclockwise?

@export_group("Remote Control")
@export var controllable:bool = false # can the manipulatable be remotely controlled by another manipulatable?
@export var follow_nearest_snap_point:bool = false # during remote control, does this manipulatable move freely, or does it snap to the nearest snap-point (when available)?

@export_group("Locking")
@export var lock_sources:Array[Activatable] = [] # which devices control the manipulatable's "locked" status?
@export var lock_wiggle:float = 1.5 # how much play is there in the joint of a locked manipulatable? (in degrees)
@export var lock_immediately:bool = false # does a locked manipulatable stop whereever it is immediately, or does it wait until it hits the next snap-point to lock?

var locked:bool = false
var lock_queued:bool
var hard_snapped:bool = false
var soft_snapped:bool = false

var manip_player:Node
var manip_point:Vector3
var manip_delta:Vector2

var plane_normal_sign:float = 1.0

var initial_basis_body:Basis
var initial_position_body:Vector3
var initial_basis_joint:Basis
var travel_upper:float
var travel_lower:float
var travel_bounds_enforced:bool
var travel_breadth:float
var moment_of_inertia:float

var travel_position:Variant = null # a rare case where dynamic typing is useful -- travel_position can represent a float OR a vector2, depending on the type of manipulatable.
var target_position:Variant = null # target position too

enum TRAVEL_ENDPOINT {NEAR_CW_END, NEAR_CCW_END, FREE}
var travel_endpoint:TRAVEL_ENDPOINT = TRAVEL_ENDPOINT.FREE

var travel_angle_accumulated:float = 0.0
var travel_angle_previous:float = 0.0

#########################################################################################################################################

func initiate_interaction(player:Node,point:Vector3) -> void:
	if not interacting:
		if is_instance_valid(player) and player is Node3D and is_instance_valid(moving_body) and is_instance_valid(joint):
			var headEyes:Node3D = player.get_node_or_null("%headEyes") as Node3D
			if not is_instance_valid(headEyes):
				return
			manip_player = player
			manip_point = moving_body.to_local(point)

			# ONEAXIS and TWOAXIS manipulatables behave differently depending on which side of them you're facing when you interact.
			# for example, a door might rotate clockwise away from you when you move your mouse upward from one side, but it'd
			# be counter-clockwise if you're standing on the other side. This is what plane_normal_sign is establishing.
			var axis:Vector3 = joint.global_basis.z.normalized()
			if motionType == MOTION_TYPE.ROTATION_TWOAXIS:
				axis = (point - joint.global_position).normalized()
			var view_normal:Vector3 = headEyes.global_basis.z
			var view_up:Vector3 = headEyes.global_basis.y
			if motionType == MOTION_TYPE.ROTATION_ONEAXIS:
				# Ignore camera pitch when choosing the plane's side.
				view_up = player.global_basis.y.normalized()
				view_normal = headEyes.global_basis.x.cross(view_up).normalized()
			var alignment:float = axis.dot(view_normal)
			if is_zero_approx(alignment):
				alignment = axis.dot(view_up)
			plane_normal_sign = -1.0 if alignment < 0.0 else 1.0
			
			super.initiate_interaction(player,point)
	return

func update_interaction(mouse_delta:Vector2) -> void:
	if interacting:
		manip_delta = mouse_delta
		super.update_interaction(mouse_delta)
	return

func terminate_interaction() -> void:
	if interacting:
		manip_player = null
		manip_point = Vector3.ZERO
		manip_delta = Vector2.ZERO
		super.terminate_interaction()
	return

#########################################################################################################################################

func _ready() -> void:
	initial_basis_body = (self.global_basis.inverse() * moving_body.global_basis).orthonormalized()
	initial_basis_joint = (self.global_basis.inverse() * joint.global_basis).orthonormalized()
	initial_position_body = self.to_local(moving_body.global_position)
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			var hinge:HingeJoint3D = joint as HingeJoint3D
			if is_instance_valid(hinge) and is_instance_valid(moving_body):
				travel_position = 0.0
				if multirotate:
					hinge.set("angular_limit/enable",false)
					travel_lower = -counterclockwise_rotations * TAU
					travel_upper = clockwise_rotations * TAU
				else:
					travel_upper = hinge.get("angular_limit/upper")
					travel_lower = hinge.get("angular_limit/lower")
				travel_bounds_enforced = hinge.get("angular_limit/enable")
				travel_breadth = travel_upper - travel_lower
				moment_of_inertia = _get_moment_of_inertia()
		MOTION_TYPE.ROTATION_TWOAXIS:
			var cone:ConeTwistJoint3D = joint as ConeTwistJoint3D
			if is_instance_valid(cone) and is_instance_valid(moving_body):
				travel_position = Vector2(0,0)
				travel_upper = cone.swing_span
				travel_breadth = travel_upper * 2
				moment_of_inertia = _get_moment_of_inertia()
		MOTION_TYPE.LINEAR:
			var slider:SliderJoint3D = joint as SliderJoint3D
			if is_instance_valid(slider) and is_instance_valid(moving_body):
				travel_position = 0.0
				travel_upper = slider.get("linear_limit/upper_distance")
				travel_lower = slider.get("linear_limit/lower_distance")
				travel_breadth = travel_upper - travel_lower
	return

func _physics_process(delta:float) -> void:
	_update_travel_position()
	_update_output_value()
	_locking()
	if not locked:
		_multirotation_dynamic_limiter()
		_hard_snapping()
		_soft_snapping()
	_manipulate(delta)
	return

#########################################################################################################################################

func _update_travel_position() -> void:
	## the "travel position" is the coefficient of the manipulatable's travel along it's travel breadth. So a value of 0 represents
	## that the manipulatable is at the very beginning of it's travel, and a value of 1 represents that it's at the very end.
	var relative_transform:Transform3D = (self.global_transform.affine_inverse() * moving_body.global_transform)
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			var relative_rotation:Basis = relative_transform.basis.orthonormalized() * initial_basis_body.inverse()
			var direction_initial:Vector3 = initial_basis_joint.x
			var axis:Vector3 = -initial_basis_joint.z
			var direction_current:Vector3 = (relative_rotation * direction_initial).slide(axis).normalized()
			var travel_angle:float = direction_initial.signed_angle_to(direction_current, axis)
			if travel_bounds_enforced:
				if travel_breadth >= 0:
					travel_position = clamp((travel_angle-travel_lower)/travel_breadth,0,1)
				else:
					travel_position = 0
			else:
				if multirotate and travel_breadth >= 0:
					var angle_change:float = wrapf(travel_angle - travel_angle_previous,-PI,PI)
					travel_angle_accumulated += angle_change
					travel_angle_previous = travel_angle
					travel_position = clampf((travel_angle_accumulated-travel_lower)/travel_breadth,0,1)
				else:
					travel_position = wrapf(travel_angle / TAU,0.0,1.0)
		MOTION_TYPE.ROTATION_TWOAXIS:
			var relative_rotation:Basis = relative_transform.basis.orthonormalized() * initial_basis_body.inverse()
			var direction_initial:Vector3 = initial_basis_joint.x
			var direction_current:Vector3 = (relative_rotation * direction_initial).normalized()
			var travel_angle:float = direction_initial.angle_to(direction_current)
			var direction_swing:Vector2 = Vector2(direction_current.dot(initial_basis_joint.y), direction_current.dot(initial_basis_joint.z)).normalized()
			if travel_breadth >= 0:
				travel_position = direction_swing * (travel_angle / travel_breadth)
			else:
				travel_position = Vector2.ZERO
		MOTION_TYPE.LINEAR:
			var offset_relative:Vector3 = relative_transform.origin - initial_position_body
			var offset_world:Vector3 = self.global_basis * offset_relative
			var axis:Vector3 = (self.global_basis * initial_basis_joint.x).normalized()
			var travel_distance:float = offset_world.dot(axis)
			if travel_breadth >= 0:
				travel_position = (travel_distance-travel_lower)/travel_breadth
			else:
				travel_position = 0
	return

func _update_output_value() -> void:
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			var fraction:float = 1.0 - travel_position if inverted else travel_position
			set_value(lerp(min_value,max_value,fraction))
		MOTION_TYPE.ROTATION_TWOAXIS:
			var tilt:Vector2 = travel_position
			set_value(-tilt if inverted else tilt)
		MOTION_TYPE.LINEAR:
			var fraction:float = 1.0 - travel_position if inverted else travel_position
			set_value(lerp(min_value,max_value,fraction))
	return

func _locking() -> void:
	lock_queued = false
	for source in lock_sources:
		if is_instance_valid(source) and source.state == false:
			lock_queued = true
			break
	if lock_queued and not locked:
			match motionType:
				MOTION_TYPE.ROTATION_ONEAXIS:
					var lock_position:float = travel_position
					if not lock_immediately and snap_points > 0:
						lock_position = _find_nearest_snap_position(travel_position)
						var angle_offset:float = (lock_position - travel_position) * travel_breadth
						if multirotate:
							angle_offset = lerpf(travel_lower,travel_upper,lock_position) - travel_angle_accumulated
						elif not travel_bounds_enforced:
							angle_offset = wrapf((lock_position - travel_position) * TAU,-PI,PI)
						if rad_to_deg(absf(angle_offset)) > hard_snap_threshold:
							return
					var wiggle:float = deg_to_rad(lock_wiggle)
					var lock_target:float = lock_position * TAU
					if travel_bounds_enforced or multirotate:
						lock_target = lerpf(travel_lower,travel_upper,lock_position)
					var lower:float = lock_target - wiggle
					var upper:float = lock_target + wiggle
					if travel_bounds_enforced or multirotate:
						lower = maxf(travel_lower,lower)
						upper = minf(travel_upper,upper)
					if not travel_bounds_enforced:
						var angle_shift:float = wrapf(lock_target,-PI,PI) - lock_target
						lower += angle_shift
						upper += angle_shift
					joint.set("angular_limit/lower",lower)
					joint.set("angular_limit/upper",upper)
					joint.set("angular_limit/enable",true)
					hard_snapped = false
					locked = true
				MOTION_TYPE.ROTATION_TWOAXIS:
					if snap_points <= 0:
						return
					if lock_immediately:
						print("immediate locking is not supported on two-axis manipulatables")
					var tilt_position:Vector2 = travel_position
					var tilt_angle:float = tilt_position.length() * travel_breadth
					if rad_to_deg(tilt_angle) > hard_snap_threshold:
						return
					joint.swing_span = minf(travel_upper,deg_to_rad(lock_wiggle))
					hard_snapped = false
					locked = true
				MOTION_TYPE.LINEAR:
					var lock_position:float = travel_position
					if not lock_immediately and snap_points > 0:
						lock_position = _find_nearest_snap_position(travel_position)
						var snap_distance:float = abs(lock_position - travel_position) * travel_breadth
						if snap_distance > hard_snap_threshold:
							return
					var lock_target:float = lerp(travel_lower,travel_upper,lock_position)
					var lower:float = max(travel_lower,lock_target - lock_wiggle)
					var upper:float = min(travel_upper,lock_target + lock_wiggle)
					joint.set("linear_limit/lower_distance",lower)
					joint.set("linear_limit/upper_distance",upper)
					hard_snapped = false
					locked = true
	elif not lock_queued and locked:
		match motionType:
			MOTION_TYPE.ROTATION_ONEAXIS:
				if multirotate:
					_multirotation_dynamic_limiter(true)
				else:
					joint.set("angular_limit/lower",travel_lower)
					joint.set("angular_limit/upper",travel_upper)
					joint.set("angular_limit/enable",travel_bounds_enforced)
				locked = false
			MOTION_TYPE.ROTATION_TWOAXIS:
				joint.swing_span = travel_upper
				locked = false
			MOTION_TYPE.LINEAR:
				joint.set("linear_limit/lower_distance",travel_lower)
				joint.set("linear_limit/upper_distance",travel_upper)
				locked = false
	return

func _multirotation_dynamic_limiter(force:bool = false) -> void:
	## Godot/Jolt joints don't support joint limits in excess of 180deg, so if you want to have something that rotates a finite number of times,
	## like a crank or a steering wheel, you need to define it in code, which is what this function does.
	
	if hard_snapped or not multirotate or (clockwise_rotations == 0 and counterclockwise_rotations == 0):
		return
	var endpoint:TRAVEL_ENDPOINT
	var threshold:float = deg_to_rad(90)
	if travel_angle_accumulated <= travel_lower + threshold:
		endpoint = TRAVEL_ENDPOINT.NEAR_CCW_END
	elif travel_angle_accumulated >= travel_upper - threshold:
		endpoint = TRAVEL_ENDPOINT.NEAR_CW_END
	else:
		endpoint = TRAVEL_ENDPOINT.FREE
	if endpoint != travel_endpoint or force:
		match endpoint:
			TRAVEL_ENDPOINT.FREE:
				joint.set("angular_limit/enable", false)
			TRAVEL_ENDPOINT.NEAR_CW_END:
				var center:float = wrapf(travel_upper - PI * 0.5,-PI,PI)
				joint.set("angular_limit/lower",center - PI * 0.5)
				joint.set("angular_limit/upper",center + PI * 0.5)
				joint.set("angular_limit/enable",true)
			TRAVEL_ENDPOINT.NEAR_CCW_END:
				var center:float = wrapf(travel_lower + PI * 0.5,-PI,PI)
				joint.set("angular_limit/lower",center - PI * 0.5)
				joint.set("angular_limit/upper",center + PI * 0.5)
				joint.set("angular_limit/enable",true)
		travel_endpoint = endpoint
	return

func _manipulate(delta:float) -> void:
	if manip_player == null:
		return
	var world_point:Vector3 = moving_body.to_global(manip_point)
	var headEyes:Node3D = manip_player.get_node("%headEyes")
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			var axis:Vector3 = joint.global_basis.z.normalized()
			var offset_radial:Vector3 = world_point - joint.global_position
			if offset_radial.is_zero_approx():
				return
			var direction_radial:Vector3 = offset_radial.slide(axis).normalized()
			var direction_swing:Vector3 = axis.cross(direction_radial)
			var relative_right:Vector3 = headEyes.global_basis.x
			var relative_up:Vector3 = headEyes.global_basis.y
			var movement_relative_camera:Vector3 = (relative_right * manip_delta.x - relative_up * manip_delta.y)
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
			var offset_radial:Vector3 = world_point - joint.global_position
			if offset_radial.is_zero_approx():
				return
			var direction_radial:Vector3 = offset_radial.normalized()
			var relative_right:Vector3 = headEyes.global_basis.x
			var relative_up:Vector3 = headEyes.global_basis.y
			var movement_relative_camera:Vector3 = (relative_right * manip_delta.x - relative_up * manip_delta.y)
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
			var direction_relative:Vector3 = (headEyes.global_position - world_point).normalized()
			var plane_normal:Vector3 = direction_relative.slide(axis)
			if plane_normal.length() < 0.01:
				return
			plane_normal = plane_normal.normalized()
			var relative_right:Vector3 = headEyes.global_basis.x
			var relative_up:Vector3 = headEyes.global_basis.y
			var movement_relative_camera:Vector3 = (relative_right * manip_delta.x - relative_up * manip_delta.y)
			var view_normal:Vector3 = headEyes.global_basis.z.normalized()
			var plane_rotation:Quaternion = Quaternion(view_normal, plane_normal)
			var movement_relative_plane:Vector3 = plane_rotation * movement_relative_camera
			var raw_slide_magnitude:float = movement_relative_plane.dot(axis)
			if not is_zero_approx(raw_slide_magnitude):
				moving_body.sleeping = false
				var force = -axis * raw_slide_magnitude * SETTINGS.interaction_sensitivity
				moving_body.apply_central_impulse(force)
	return

func _hard_snapping() -> void:
	if not hard_snapping:
		hard_snapped = false
		return
	if not is_instance_valid(moving_body) or not is_instance_valid(joint):
		hard_snapped = false
		return
	if travel_upper <= travel_lower or snap_points <= 0:
		hard_snapped = false
		return
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			if interacting and hard_snapped:
				joint.set("angular_limit/lower",travel_lower)
				joint.set("angular_limit/upper",travel_upper)
				hard_snapped = false
				if multirotate:
					_multirotation_dynamic_limiter(true)
				else:
					joint.set("angular_limit/enable",travel_bounds_enforced)
			elif not interacting and not hard_snapped:
				var snap_position:Variant = _find_nearest_snap_position(travel_position)
				var angle_offset:float = (snap_position - travel_position) * (travel_upper - travel_lower)
				if rad_to_deg(abs(angle_offset)) <= hard_snap_threshold:
					var snap_target:float = lerp(travel_lower,travel_upper,snap_position)
					var lower:float = max(travel_lower,snap_target - deg_to_rad(hard_snap_threshold))
					var upper:float = min(travel_upper,snap_target + deg_to_rad(hard_snap_threshold))
					if multirotate:
						var angle_shift:float = wrapf(snap_target,-PI,PI) - snap_target
						lower += angle_shift
						upper += angle_shift
					joint.set("angular_limit/lower",lower)
					joint.set("angular_limit/upper",upper)
					joint.set("angular_limit/enable",true)
					hard_snapped = true
		MOTION_TYPE.ROTATION_TWOAXIS:
			if interacting and hard_snapped:
				joint.swing_span = travel_upper
				hard_snapped = false
			elif not interacting and not hard_snapped:
				var tilt_position:Vector2 = travel_position
				var tilt_angle:float = tilt_position.length() * travel_breadth
				if rad_to_deg(tilt_angle) <= hard_snap_threshold:
					joint.swing_span = minf(travel_upper,deg_to_rad(hard_snap_threshold))
					hard_snapped = true
		MOTION_TYPE.LINEAR:
			if interacting and hard_snapped:
				joint.set("linear_limit/lower_distance",travel_lower)
				joint.set("linear_limit/upper_distance",travel_upper)
				hard_snapped = false
			elif not interacting and not hard_snapped:
				var snap_position = _find_nearest_snap_position(travel_position)
				var snap_offset:float = snap_position - travel_position
				var snap_distance:float = abs(snap_offset) * (travel_upper - travel_lower)
				if snap_distance <= hard_snap_threshold:
					var snap_target:float = lerp(travel_lower,travel_upper,snap_position)
					var lower:float = max(travel_lower,snap_target - hard_snap_threshold)
					var upper:float = min(travel_upper,snap_target + hard_snap_threshold)
					joint.set("linear_limit/lower_distance",lower)
					joint.set("linear_limit/upper_distance",upper)
					hard_snapped = true
	return

func _soft_snapping() -> void:
	if not soft_snapping or hard_snapped:
		soft_snapped = false
		return
	if interacting and not soft_snap_during_interaction:
		soft_snapped = false
		return
	if not is_instance_valid(moving_body) or not is_instance_valid(joint):
		soft_snapped = false
		return
	if travel_upper <= travel_lower or snap_points <= 0:
		soft_snapped = false
		return
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			var snap_position:Variant = _find_nearest_snap_position(travel_position)
			var angle_offset:float = (snap_position - travel_position) * (travel_upper - travel_lower)
			if rad_to_deg(abs(angle_offset)) <= soft_snap_threshold and not is_zero_approx(angle_offset):
				var axis:Vector3 = -joint.global_basis.z.normalized()
				var torque:Vector3 = axis * angle_offset * soft_snap_strength * moment_of_inertia
				moving_body.apply_torque(torque)
				soft_snapped = true
			else:
				soft_snapped = false
		MOTION_TYPE.ROTATION_TWOAXIS:
			var stick_direction:Vector3 = moving_body.global_basis.y.normalized()
			var center:Vector3 = joint.global_basis.x.normalized()
			var tilt_angle:float = stick_direction.angle_to(center)
			var tilt_axis:Vector3 = stick_direction.cross(center)
			if rad_to_deg(tilt_angle) <= soft_snap_threshold and not tilt_axis.is_zero_approx():
				var torque:Vector3 = tilt_axis.normalized() * tilt_angle * soft_snap_strength * moment_of_inertia
				moving_body.apply_torque(torque)
				soft_snapped = true
			else:
				soft_snapped = false
		MOTION_TYPE.LINEAR:
			var snap_position = _find_nearest_snap_position(travel_position)
			var snap_offset:float = snap_position - travel_position
			var snap_distance:float = abs(snap_offset) * (travel_upper - travel_lower)
			if snap_distance <= soft_snap_threshold and not is_zero_approx(snap_distance):
				var axis:Vector3 = joint.global_basis.x.normalized()
				var force:Vector3 = axis * snap_offset * soft_snap_strength * moving_body.mass
				moving_body.apply_central_force(force)
				soft_snapped = true
			else:
				soft_snapped = false
	return

func receive_value(incoming_value:Variant) -> void:
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			if incoming_value is float or incoming_value is int:
				target_position = clamp(float(incoming_value),0.0,1.0)
		MOTION_TYPE.ROTATION_TWOAXIS:
			if incoming_value is Vector2:
				var tilt:Vector2 = incoming_value
				target_position = tilt.limit_length(1.0)
		MOTION_TYPE.LINEAR:
			if incoming_value is float or incoming_value is int:
				target_position = clamp(float(incoming_value),0.0,1.0)
	return

func _get_moment_of_inertia() -> float:
	if not is_instance_valid(moving_body) or not is_instance_valid(joint):
		return 0.0
	var axis:Vector3
	match motionType:
		MOTION_TYPE.ROTATION_ONEAXIS:
			axis = joint.global_basis.z.normalized()
		MOTION_TYPE.ROTATION_TWOAXIS:
			axis = joint.global_basis.y.normalized()
		MOTION_TYPE.LINEAR:
			return 0.0
	var body_state:PhysicsDirectBodyState3D = PhysicsServer3D.body_get_direct_state(moving_body.get_rid())
	if body_state == null:
		return 0.0
	var inverse_inertia:Basis = body_state.inverse_inertia_tensor
	if inverse_inertia.determinant() == 0.0:
		return 0.0
	var center_inertia:float = axis.dot(inverse_inertia.inverse() * axis)
	var center_world:Vector3 = body_state.transform.origin + body_state.center_of_mass
	var pivot_offset:Vector3 = center_world - joint.global_position
	var pivot_inertia:float = moving_body.mass * pivot_offset.cross(axis).length_squared()
	return center_inertia + pivot_inertia

func _get_snap_positions() -> Array:
	var positions:Array = []
	if snap_points > 0:
		if motionType == MOTION_TYPE.ROTATION_TWOAXIS:
			positions.append(Vector2.ZERO)
		elif snap_points == 1:
			positions.append(0.5)
		else:
			for index in range(snap_points):
				positions.append(float(index) / (snap_points - 1))
	return positions

func _find_nearest_snap_position(pos:float) -> float:
	var nearest_position:Variant = null
	var nearest_distance:float = INF
	for snap_position in _get_snap_positions():
		var distance:float = absf(pos - snap_position)
		if distance < nearest_distance:
			nearest_position = snap_position
			nearest_distance = distance
	return nearest_position
