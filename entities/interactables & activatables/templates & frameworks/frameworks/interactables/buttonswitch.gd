extends Interactable
class_name ButtonSwitch
## "Buttonswitches" are simple interactables that change state when interacted with. They're
## most useful when you need something to behave like a button, or a switch. Hence the name.

enum BEHAVIOR {PRESS,TOGGLE,HOLD}
@export var behavior:BEHAVIOR = BEHAVIOR.PRESS
@export var duration:float = 0.15

var timer:Timer = Timer.new()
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
		super.initiate_interaction(player,point)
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
	return

func terminate_interaction() -> void:
	if interacting:
		super.terminate_interaction()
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
	return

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
	set_value(max_value if new_state else min_value)
	return
