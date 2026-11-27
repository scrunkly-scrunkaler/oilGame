extends RigidBody3D

@export var fwd:Activatable
@export var bck:Activatable
@export var lft:Activatable
@export var rgt:Activatable

func _ready() -> void:
	return

func _physics_process(delta:float) -> void:
	var force_forward = -global_basis.x * 10
	var force_backward = global_basis.x * 10
	var force_left = Vector3(0,10,0)
	var force_right = Vector3(0,-10,0)
	self.apply_central_force(self.mass * force_forward * fwd.value)
	self.apply_central_force(self.mass * force_backward * bck.value)
	self.apply_torque(self.mass * force_left * lft.value)
	self.apply_torque(self.mass * force_right * rgt.value)
	return
