extends Activatable
class_name Interactable
## "Interactables" are Activatables that can be directly interacted with. Interactables can activate Activatables.
## They can also target other Interactables, so you can have a button that toggles the state of another button, or something.

signal interaction_initiated(player:Node,point:Vector3)
signal interaction_updated(mouse_delta:Vector2)
signal interaction_terminated

enum BEHAVIOR {PRESS,TOGGLE,HOLD}
@export var behavior:BEHAVIOR = BEHAVIOR.PRESS
@export var duration:float = 0.15
@export var inverted:bool = false
@export var on_value:float = 1.0
@export var off_value:float = 0.0

var timer:Timer = Timer.new()
var interacting:bool = false
var on_state:bool
var off_state:bool
var release_queued:bool = false

#########################################################################################################################################

func _ready() -> void:
	on_state = not inverted
	off_state = inverted
	
	add_child(timer)
	timer.one_shot = true
	timer.timeout.connect(_onTimeout)
	_set_state_and_value(off_state)
	return

#########################################################################################################################################

func initiate_interaction(player:Node,point:Vector3) -> void:
	if not interacting:
		interacting = true
		release_queued = false
		match behavior:
			BEHAVIOR.PRESS:
				if timer.is_stopped():
					timer.start(duration)
					_set_state_and_value(on_state)
			BEHAVIOR.TOGGLE:
				if timer.is_stopped():
					timer.start(duration)
					_set_state_and_value(not state)
			BEHAVIOR.HOLD:
				if timer.is_stopped():
					timer.start(duration)
					_set_state_and_value(on_state)
		interaction_initiated.emit(player,point)
	return

func update_interaction(mouse_delta:Vector2) -> void:
	if interacting:
		interaction_updated.emit(mouse_delta)
	return

func terminate_interaction() -> void:
	if interacting:
		match behavior:
			BEHAVIOR.PRESS:
				pass
			BEHAVIOR.TOGGLE:
				pass
			BEHAVIOR.HOLD:
				if timer.is_stopped():
					_set_state_and_value(off_state)
				else:
					release_queued = true
		interacting = false
		interaction_terminated.emit()

#########################################################################################################################################

func _onTimeout() -> void:
	match behavior:
		BEHAVIOR.PRESS:
			_set_state_and_value(off_state)
		BEHAVIOR.TOGGLE:
			pass
		BEHAVIOR.HOLD:
			if release_queued:
				release_queued = false
				_set_state_and_value(off_state)
	return

func _set_state_and_value(new_state:bool) -> void:
	set_state(new_state)
	set_value(on_value if new_state else off_value)
	return
