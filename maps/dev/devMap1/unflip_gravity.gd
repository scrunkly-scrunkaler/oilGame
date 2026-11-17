extends Node

func run(interactor) -> void:
	PhysicsServer3D.area_set_param(
		get_viewport().get_world_3d().space,
		PhysicsServer3D.AREA_PARAM_GRAVITY_VECTOR,
		Vector3.DOWN
	)
	return
