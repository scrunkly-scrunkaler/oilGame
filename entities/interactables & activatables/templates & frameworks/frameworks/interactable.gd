extends Activatable
class_name Interactable
## "Interactables" are Activatables that can be directly interacted with. Interactables can activate Activatables.
## They can also target other Interactables, so you can have a button that toggles the state of another button, or something.
## This is the framework upon which more complex, readily usable interactables are built upon.

signal interaction_initiated(player:Node,point:Vector3)
signal interaction_updated(mouse_delta:Vector2)
signal interaction_terminated

@export var inverted:bool = false
@export var min_value:float = 0.0
@export var max_value:float = 1.0

var interacting:bool = false

#########################################################################################################################################

func initiate_interaction(player:Node,point:Vector3) -> void:
	if not interacting:
		interacting = true
		interaction_initiated.emit(player,point)
	return

func update_interaction(mouse_delta:Vector2) -> void:
	if interacting:
		interaction_updated.emit(mouse_delta)
	return

func terminate_interaction() -> void:
	if interacting:
		interacting = false
		interaction_terminated.emit()
	return
