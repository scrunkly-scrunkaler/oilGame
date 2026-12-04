extends Node
@export var player:RigidBody3D
## player_physics_localization includes everything pertaining to the transition between localized physics spaces.
## chiefly, this relates to vehicles, but it can also apply to anything that has a localized physics area, like moving platforms.

### adjustables ###

@export_range(0,1,0.1) var camera_transition_time:float = 1.0

class VehicleCamera extends Camera3D:
	var update_view:Callable
	var mouse_handler:Callable
	
	func _process(delta:float) -> void:
		if not update_view.is_valid():
			queue_free()
			return
		update_view.call(delta)

	func _unhandled_input(event:InputEvent) -> void:
		if mouse_handler.is_valid():
			mouse_handler.call(event)

var vehicle_camera:VehicleCamera
var localized_vehicle:RigidBody3D
var handoff_active:bool = false
var handoff_elapsed:float = 0
var outgoing_view:Quaternion = Quaternion.IDENTITY
var handoff_pivot_rotation:Quaternion = Quaternion.IDENTITY
var previous_pivot_rotation:Quaternion = Quaternion.IDENTITY
var previous_vehicle_rotation:Quaternion = Quaternion.IDENTITY
var pivot_interpolation_mode:Node.PhysicsInterpolationMode
var departure_angular_velocity:Vector3 = Vector3(0, 0, 0)

func is_grounded_on_vehicle(vehicle:RigidBody3D) -> bool:
	return %core.moveState == %core.MOVEMENT_STATE.GROUNDED

func capture_camera_handoff() -> void:
	var active_camera:Camera3D = vehicle_camera if is_instance_valid(vehicle_camera) else %camera
	outgoing_view = active_camera.get_camera_transform().basis.get_rotation_quaternion()

func set_localized_vehicle(vehicle:RigidBody3D) -> void:
	%core.oldLegRayIDs.clear()
	%core.physStepHeightPID.reset()
	if is_instance_valid(%interaction.active_interactable):
		%interaction.active_interactable.terminate_interaction()
		%interaction.active_interactable = null
		%mouselook.mouseState = %mouselook.MOUSE_STATE.LOOK
	
	# Carry the current amount of vehicle rotation if another transfer interrupts the handoff.
	var was_handoff_active:bool = handoff_active
	var previous_weight:float = smoothstep(0.0, 1.0, handoff_elapsed / camera_transition_time) if was_handoff_active and camera_transition_time > 0 else 1.0
	departure_angular_velocity *= 1.0 - previous_weight
	if is_instance_valid(localized_vehicle):
		departure_angular_velocity += localized_vehicle.angular_velocity * previous_weight
	localized_vehicle = vehicle
	handoff_elapsed = 0
	var incoming_angular_velocity:Vector3 = vehicle.angular_velocity if vehicle != null else Vector3(0, 0, 0)
	handoff_active = camera_transition_time > 0 and (not incoming_angular_velocity.is_zero_approx() or not departure_angular_velocity.is_zero_approx())
	if handoff_active:
		if not was_handoff_active:
			pivot_interpolation_mode = %headPivot.physics_interpolation_mode
			%headPivot.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		var eye_basis:Basis = (%headPivot.global_basis.inverse() * %camera.global_basis).orthonormalized()
		handoff_pivot_rotation = (outgoing_view * eye_basis.get_rotation_quaternion().inverse()).normalized()
		previous_pivot_rotation = %headPivot.quaternion
		if vehicle != null:
			previous_vehicle_rotation = vehicle.get_global_transform_interpolated().basis.orthonormalized().get_rotation_quaternion()
	elif was_handoff_active:
		_end_camera_handoff()

	if vehicle == null:
		if is_instance_valid(vehicle_camera):
			var vehicle_hud:CanvasLayer = vehicle_camera.get_node_or_null(^"HUD") as CanvasLayer
			if vehicle_hud != null:
				vehicle_hud.reparent(player)
				vehicle_hud.owner = player
				vehicle_hud.unique_name_in_owner = true
			# The player receives mouse input directly again in the main viewport.
			vehicle_camera.mouse_handler = Callable()
		if not handoff_active or not is_instance_valid(vehicle_camera):
			if handoff_active:
				_end_camera_handoff()
			_finish_vehicle_camera()
		else:
			_update_vehicle_camera(0)
			vehicle_camera.make_current()
		return

	if not is_instance_valid(vehicle_camera):
		vehicle_camera = VehicleCamera.new()
		vehicle_camera.update_view = _update_vehicle_camera
		vehicle_camera.top_level = true
		vehicle_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		vehicle_camera.process_priority = player.process_priority + 1
		vehicle_camera.near = %camera.near
		vehicle_camera.far = %camera.far
		vehicle.get_viewport().add_child(vehicle_camera)
	vehicle_camera.mouse_handler = %mouselook.mouse_movement
	if has_node(^"%HUD"):
		%HUD.reparent(vehicle_camera)
	_update_vehicle_camera(0)
	vehicle_camera.make_current()

func _update_vehicle_camera(delta:float) -> void:
	var vehicle_pose:Transform3D = Transform3D.IDENTITY
	if is_instance_valid(localized_vehicle):
		vehicle_pose = localized_vehicle.get_global_transform_interpolated()
	if handoff_active and camera_transition_time <= 0:
		_end_camera_handoff()
		if not is_instance_valid(localized_vehicle):
			_finish_vehicle_camera()
			return

	if handoff_active:
		var neck_pose:Transform3D = vehicle_pose * %headNeck.get_global_transform_interpolated()
		_update_handoff_pivot(delta, vehicle_pose.basis, neck_pose.basis)
		# Follow the interpolated neck and the live pivot, just like the player's camera rig.
		var camera_from_neck:Transform3D = %headNeck.global_transform.affine_inverse() * %camera.global_transform
		vehicle_camera.global_transform = neck_pose * camera_from_neck
		if handoff_elapsed >= camera_transition_time:
			_end_camera_handoff()
			if not is_instance_valid(localized_vehicle):
				_finish_vehicle_camera()
				return
	else:
		vehicle_camera.global_transform = vehicle_pose * %camera.get_global_transform_interpolated()
	vehicle_camera.fov = %camera.fov

func _update_handoff_pivot(delta:float, vehicle_basis:Basis, neck_basis:Basis) -> void:
	var step_time:float = clampf(camera_transition_time - handoff_elapsed, 0, delta)
	var weight:float = smoothstep(0.0, 1.0, (handoff_elapsed + step_time * 0.5) / camera_transition_time)
	# Apply look input added since the last pivot update without reapplying our own rotation.
	var look_step:Quaternion = previous_pivot_rotation.inverse() * %headPivot.quaternion
	handoff_pivot_rotation *= look_step
	var carried_speed:float = departure_angular_velocity.length()
	if carried_speed > 0:
		var carried_step:Quaternion = Quaternion(departure_angular_velocity / carried_speed, carried_speed * step_time * (1.0 - weight))
		handoff_pivot_rotation = carried_step * handoff_pivot_rotation
	if is_instance_valid(localized_vehicle):
		var vehicle_rotation:Quaternion = vehicle_basis.orthonormalized().get_rotation_quaternion()
		var vehicle_step:Quaternion = (vehicle_rotation * previous_vehicle_rotation.inverse()).normalized()
		if delta > 0:
			weight = lerpf(1.0, weight, step_time / delta)
		handoff_pivot_rotation = Quaternion.IDENTITY.slerp(vehicle_step, weight) * handoff_pivot_rotation
		previous_vehicle_rotation = vehicle_rotation
	handoff_pivot_rotation = handoff_pivot_rotation.normalized()
	%headPivot.basis = neck_basis.orthonormalized().inverse() * Basis(handoff_pivot_rotation)
	previous_pivot_rotation = %headPivot.quaternion
	handoff_elapsed += step_time

func _end_camera_handoff() -> void:
	handoff_active = false
	%headPivot.physics_interpolation_mode = pivot_interpolation_mode
	%headPivot.reset_physics_interpolation()

func _finish_vehicle_camera() -> void:
	%camera.make_current()
	if is_instance_valid(vehicle_camera):
		vehicle_camera.queue_free()
		vehicle_camera = null
