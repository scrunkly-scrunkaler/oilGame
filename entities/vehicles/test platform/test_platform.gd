extends RigidBody3D

@export var steering:Activatable
@export var throttle:Activatable
@export var reverse:Activatable

func _physics_process(delta:float) -> void:
	var force_forward = -global_basis.x * 10
	var force_backward = global_basis.x * 1
	var force_left = Vector3(0,30,0)
	self.apply_central_force(self.mass * force_forward * throttle.value)
	self.apply_central_force(self.mass * force_backward * reverse.value)
	self.apply_torque(self.mass * force_left * snapped(-steering.value,0.05))
	return
