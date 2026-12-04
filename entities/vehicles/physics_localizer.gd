extends Node
## Attach directly under the vehicle's world-space RigidBody3D. Author the
## local scene around the same origin as the vehicle body.

## An editable sibling branch that moves into this viewport when the vehicle enters the tree.
@export var vehicle:RigidBody3D
@export var interior:Node
@export var boarding_area:Area3D
@export var exit_margin:Vector3 = Vector3(0.2, 0.4, 0.2)

var mesh_copies:Dictionary[MeshInstance3D, MeshInstance3D] = {}
var collision_copies:Dictionary[CollisionShape3D, CollisionShape3D] = {}
var local_bodies:Dictionary[int, Node] = {}
var exit_shapes:Dictionary[CollisionShape3D, CollisionShape3D] = {}
var exit_area:Area3D
var local_viewport:SubViewport

func _notification(what:int) -> void:
	if what == NOTIFICATION_PARENTED:
		var parent:Node = get_parent()
		if not parent.is_inside_tree():
			# The parent enters before its children, so the interior starts in the local world.
			parent.tree_entered.connect(_create_local_viewport.bind(parent), CONNECT_ONE_SHOT)

func _create_local_viewport(parent:Node) -> void:
	if get_parent() != parent or is_instance_valid(local_viewport):
		return
	local_viewport = SubViewport.new()
	local_viewport.name = "SubViewport"
	local_viewport.own_world_3d = true
	local_viewport.handle_input_locally = false
	local_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(local_viewport)
	if is_instance_valid(interior) and interior.get_parent() == parent:
		interior.reparent(local_viewport, false)

func _ready() -> void:
	set_physics_process(false)
	_create_copies.call_deferred()

func _create_copies() -> void:
	if not is_inside_tree():
		return
	if vehicle == null:
		push_error("Localized vehicle viewport needs a RigidBody3D parent.")
		return
	if local_viewport == null:
		_create_local_viewport(vehicle)
	_create_mesh_copies(local_viewport)
	for source:CollisionShape3D in local_viewport.find_children("*", "CollisionShape3D", true, false):
		if source.get_viewport() == local_viewport:
			_create_collision_copy(source, vehicle)
	_create_exit_area()
	set_physics_process(true)

func _create_exit_area() -> void:
	if is_instance_valid(boarding_area):
		for child:Node in boarding_area.get_children():
			var source:CollisionShape3D = child as CollisionShape3D
			if source != null and source.shape is BoxShape3D:
				var copy:CollisionShape3D = CollisionShape3D.new()
				copy.shape = BoxShape3D.new()
				exit_shapes[source] = copy
	if exit_shapes.is_empty():
		push_warning("Vehicle boarding needs a BoxShape3D in its boarding area.")
		return

	exit_area = Area3D.new()
	exit_area.collision_layer = 0
	exit_area.collision_mask = 0xFFFFFFFF
	exit_area.monitorable = false
	_update_exit_shapes()
	for copy:CollisionShape3D in exit_shapes.values():
		exit_area.add_child(copy)
	local_viewport.add_child(exit_area)
	vehicle.max_contacts_reported = maxi(vehicle.max_contacts_reported, 64)
	for body:RigidBody3D in local_viewport.find_children("*", "RigidBody3D", true, false):
		if body.get_viewport() == local_viewport:
			local_bodies[body.get_instance_id()] = null # Interior bodies have no previous exterior parent.

func _update_exit_shapes() -> void:
	var world_to_local:Transform3D = vehicle.global_transform.affine_inverse()
	for source:CollisionShape3D in exit_shapes:
		var copy:CollisionShape3D = exit_shapes[source]
		var box:BoxShape3D = copy.shape as BoxShape3D
		var source_box:BoxShape3D = source.shape as BoxShape3D
		var local_pose:Transform3D = world_to_local * source.global_transform
		if not copy.transform.is_equal_approx(local_pose):
			copy.transform = local_pose
		if copy.disabled != source.disabled:
			copy.disabled = source.disabled
		var size:Vector3 = source_box.size + exit_margin * 2
		if box.size != size:
			box.size = size

func _create_mesh_copies(container:Node) -> void:
	for source:MeshInstance3D in container.find_children("*", "MeshInstance3D", true, false):
		if source.get_viewport() == local_viewport:
			_create_mesh_copy(source, vehicle)

func _create_mesh_copy(source:MeshInstance3D,vehicle:RigidBody3D) -> void:
	var copy:MeshInstance3D = MeshInstance3D.new()
	copy.mesh = source.mesh
	copy.material_override = source.material_override
	copy.material_overlay = source.material_overlay
	copy.layers = source.layers
	copy.cast_shadow = source.cast_shadow
	for surface:int in range(source.get_surface_override_material_count()):
		copy.set_surface_override_material(surface, source.get_surface_override_material(surface))
	copy.transform = source.global_transform
	copy.visible = source.is_visible_in_tree()
	vehicle.add_child(copy)
	copy.reset_physics_interpolation()
	mesh_copies[source] = copy
	source.tree_exiting.connect(_remove_mesh_copy.bind(source), CONNECT_ONE_SHOT)

func _create_collision_copy(source:CollisionShape3D,vehicle:RigidBody3D) -> void:
	var copy:CollisionShape3D = CollisionShape3D.new()
	copy.shape = source.shape
	copy.disabled = source.disabled
	copy.transform = source.global_transform
	vehicle.add_child(copy)
	collision_copies[source] = copy
	source.tree_exiting.connect(_remove_collision_copy.bind(source), CONNECT_ONE_SHOT)

func _physics_process(_delta:float) -> void:
	if is_instance_valid(exit_area):
		_update_exit_shapes()
		_update_boarding()
	for source:MeshInstance3D in mesh_copies:
		var copy:MeshInstance3D = mesh_copies[source]
		if copy.transform != source.global_transform:
			copy.transform = source.global_transform
		copy.visible = source.is_visible_in_tree()
		for surface:int in range(source.get_surface_override_material_count()):
			var material:Material = source.get_surface_override_material(surface)
			if copy.get_surface_override_material(surface) != material:
				copy.set_surface_override_material(surface, material)
	for source:CollisionShape3D in collision_copies:
		var copy:CollisionShape3D = collision_copies[source]
		if copy.transform != source.global_transform:
			copy.transform = source.global_transform
		if copy.disabled != source.disabled:
			copy.set_deferred(&"disabled", source.disabled)

func _update_boarding() -> void:
	# Test exits before moving new bodies into the local area's overlap list.
	for body_id:int in local_bodies.keys():
		var body:RigidBody3D = instance_from_id(body_id) as RigidBody3D
		if body == null or not body.is_inside_tree() or body.get_viewport() != local_viewport:
			local_bodies.erase(body_id)
		elif not exit_area.overlaps_body(body):
			_disembark(body)

	var hull_contacts:Dictionary[RID, bool] = {}
	var state:PhysicsDirectBodyState3D = PhysicsServer3D.body_get_direct_state(vehicle.get_rid())
	if state != null:
		for index:int in range(state.get_contact_count()):
			hull_contacts[state.get_contact_collider(index)] = true
	
	for candidate:Node3D in boarding_area.get_overlapping_bodies():
		var body:RigidBody3D = candidate as RigidBody3D
		if body == null or vehicle == body or vehicle.is_ancestor_of(body):
			continue
		if body.get_world_3d() != vehicle.get_world_3d():
			continue
		if hull_contacts.has(body.get_rid()):
			_board(body)
			continue

		var vehicle_handler:Node = body.get_node_or_null(^"%physics_localization")
		if vehicle_handler != null and vehicle_handler.has_method(&"is_grounded_on_vehicle") and vehicle_handler.is_grounded_on_vehicle(vehicle):
			_board(body)

func _board(body:RigidBody3D) -> void:
	var local_pose:Transform3D = vehicle.global_transform.affine_inverse() * body.global_transform
	var inverse_basis:Basis = vehicle.global_basis.inverse()
	var frame_velocity:Vector3 = _vehicle_velocity_at(_center_of_mass(body))
	var local_velocity:Vector3 = inverse_basis * (body.linear_velocity - frame_velocity)
	var local_spin:Vector3 = inverse_basis * (body.angular_velocity - vehicle.angular_velocity)
	local_bodies[body.get_instance_id()] = body.get_parent()
	_transfer(body, local_viewport, local_pose, local_velocity, local_spin, vehicle)

func _disembark(body:RigidBody3D) -> void:
	var body_id:int = body.get_instance_id()
	var exterior_parent:Node = local_bodies[body_id]
	local_bodies.erase(body_id)
	if not is_instance_valid(exterior_parent) or not exterior_parent.is_inside_tree():
		exterior_parent = vehicle.get_parent()
	var world_pose:Transform3D = vehicle.global_transform * body.global_transform
	var frame_velocity:Vector3 = _vehicle_velocity_at(vehicle.to_global(_center_of_mass(body)))
	var world_velocity:Vector3 = vehicle.global_basis * body.linear_velocity + frame_velocity
	var world_spin:Vector3 = vehicle.global_basis * body.angular_velocity + vehicle.angular_velocity
	_transfer(body, exterior_parent, world_pose, world_velocity, world_spin)

func _center_of_mass(body:RigidBody3D) -> Vector3:
	var state:PhysicsDirectBodyState3D = PhysicsServer3D.body_get_direct_state(body.get_rid())
	return body.to_global(state.center_of_mass_local) if state != null else body.global_position

func _vehicle_velocity_at(world_position:Vector3) -> Vector3:
	return vehicle.linear_velocity + vehicle.angular_velocity.cross(world_position - _center_of_mass(vehicle))

func _transfer(body:RigidBody3D, destination:Node, pose:Transform3D, velocity:Vector3, spin:Vector3, localized_vehicle:RigidBody3D = null) -> void:
	var vehicle_handler:Node = body.get_node_or_null(^"%physics_localization")
	if vehicle_handler != null and vehicle_handler.has_method(&"capture_camera_handoff"):
		vehicle_handler.capture_camera_handoff()
	body.reparent(destination, false)
	body.global_transform = pose
	body.linear_velocity = velocity
	body.angular_velocity = spin
	body.sleeping = false
	body.reset_physics_interpolation()
	if localized_vehicle != null:
		_create_mesh_copies(body)
	if vehicle_handler != null and vehicle_handler.has_method(&"set_localized_vehicle"):
		vehicle_handler.set_localized_vehicle(localized_vehicle)

func _remove_mesh_copy(source:MeshInstance3D) -> void:
	mesh_copies[source].queue_free()
	mesh_copies.erase(source)

func _remove_collision_copy(source:CollisionShape3D) -> void:
	collision_copies[source].queue_free()
	collision_copies.erase(source)
