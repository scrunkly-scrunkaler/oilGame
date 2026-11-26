extends Node3D
class_name Activatable
## "Activatables" are simple. They do a thing when you activate them. The thing can be whatever you want, defined in a custom script.
## How do you activate them? With an Interactable.

signal state_changed(state:bool)
signal value_changed(value:Variant)

@export var targets:Array[Activatable] = []

var state:bool = false
var value:Variant = 0.0

#########################################################################################################################################

func set_state(new_state:bool) -> void:
	if state != new_state:
		state = new_state
		state_changed.emit(state)
	
		for target in targets:
			if is_instance_valid(target) and target != self:
				if target is Interactable:
					if state:
						target.initiate_interaction.call_deferred(null,target.global_position)
					else:
						target.terminate_interaction.call_deferred()
				else:
					target.set_state(state)
	return

func set_value(new_value:Variant) -> void:
	if typeof(value) != typeof(new_value) or value != new_value:
		value = new_value
		value_changed.emit(value)
	
		for target in targets:
			if is_instance_valid(target) and target != self:
				if target is Manipulatable:
					target.receive_value(value)
				elif not (target is Interactable):
					target.set_value(value)
	return
