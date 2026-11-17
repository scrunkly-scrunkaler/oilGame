extends Node
class_name Activatable
@export var onActivate:Node
@export var onDeactivate:Node

var is_active:bool = false

func activate(interactor) -> void:
	is_active = true
	if onActivate != null and onActivate.has_method("run"):
		onActivate.run(interactor)
	return

func deactivate(interactor) -> void:
	is_active = false
	if onDeactivate != null and onDeactivate.has_method("run"):
		onDeactivate.run(interactor)
	return
