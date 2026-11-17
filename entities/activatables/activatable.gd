extends Node
class_name Activatable
@export var onActivate:Array[Node]
@export var onDeactivate:Array[Node]

var is_active:bool = false

func activate(interactor) -> void:
	is_active = true
	for node in onActivate:
		if node != null and node.has_method("run"):
			node.run(interactor)
	return

func deactivate(interactor) -> void:
	is_active = false
	for node in onDeactivate:
		if node != null and node.has_method("run"):
			node.run(interactor)
	return
