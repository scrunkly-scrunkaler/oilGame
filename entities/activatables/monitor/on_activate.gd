extends Node
@export var material:Material

func run(interactor) -> void:
	%screen.set_surface_override_material(0, material)
	return
