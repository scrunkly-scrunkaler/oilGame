extends Node
@export var material:Material

func run(interactor) -> void:
	%button.set_surface_override_material(0, material)
	return
