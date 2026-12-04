extends Node

@export var player: RigidBody3D

class VehicleCamera extends Camera3D:
	var eyes: Camera3D
	var vehicle: RigidBody3D
	var mouse_handler: Callable
	
	func _process(_delta: float) -> void:
		if not is_instance_valid(eyes):
			queue_free()
			return
		global_transform = vehicle.get_global_transform_interpolated() * eyes.get_global_transform_interpolated()
		fov = eyes.fov

	func _unhandled_input(event: InputEvent) -> void:
		if mouse_handler.is_valid():
			mouse_handler.call(event)

var vehicle_camera: VehicleCamera

func is_grounded_on_vehicle(vehicle: RigidBody3D) -> bool:
	var core := %core
	return core.moveState == core.MOVEMENT_STATE.GROUNDED and vehicle in core.legRays["contacts"].values()

func set_localized_vehicle(vehicle: RigidBody3D) -> void:
	%core.oldLegRayIDs.clear()
	%core.physStepHeightPID.reset()
	if is_instance_valid(%interaction.active_interactable):
		%interaction.active_interactable.terminate_interaction()
		%interaction.active_interactable = null
		%mouselook.mouseState = %mouselook.MOUSE_STATE.LOOK
	
	var eyes: Camera3D = %camera
	if vehicle == null:
		eyes.make_current()
		if is_instance_valid(vehicle_camera):
			var hud := vehicle_camera.get_node(^"HUD") as CanvasLayer
			hud.reparent(player)
			hud.owner = player
			hud.unique_name_in_owner = true
			vehicle_camera.queue_free()
			vehicle_camera = null
		return

	vehicle_camera = VehicleCamera.new()
	vehicle_camera.vehicle = vehicle
	vehicle_camera.eyes = eyes
	vehicle_camera.mouse_handler = %mouselook.mouse_movement
	vehicle_camera.top_level = true
	vehicle_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	vehicle_camera.near = eyes.near
	vehicle_camera.far = eyes.far
	vehicle_camera.fov = eyes.fov
	vehicle.add_child(vehicle_camera)
	%HUD.reparent(vehicle_camera)
	vehicle_camera.global_transform = vehicle.global_transform * eyes.global_transform
	vehicle_camera.make_current()
