extends AnimatableBody3D

@export var rotationSpeed:float = 30.0 # degrees per second around the platform's center

func _physics_process(delta:float) -> void:
	rotate_y(deg_to_rad(rotationSpeed) * delta)
