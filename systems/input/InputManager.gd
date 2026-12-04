extends Node

enum INPUTSTATE {INGAME, INMENU, INMENU_CONTEXTUAL, INPUTBLOCKED}
var currentState:INPUTSTATE = INPUTSTATE.INGAME:
	set(value):
		if currentState == value:
			return
		ACTIONS.reset_all()
		currentState = value
		_update_action_bindings()

func _ready() -> void:
	process_physics_priority = -100 # Gathering and interpreting player input needs to be the very first thing that happens on every physics tick; Everything else can come later.
	_update_action_bindings()
	return

func _physics_process(_delta:float) -> void:
	match currentState:
		INPUTSTATE.INGAME:
			actionset_INGAME.input_gatherer()
		INPUTSTATE.INMENU:
			actionset_INMENU.input_gatherer()
		INPUTSTATE.INMENU_CONTEXTUAL:
			actionset_INMENU_CONTEXTUAL.input_gatherer()
		INPUTSTATE.INPUTBLOCKED:
			pass
	return

func _update_action_bindings() -> void:
	if currentState == INPUTSTATE.INGAME:
		ACTIONS.active_action_bindings = actionset_INGAME.ACTION_BINDINGS
	else:
		ACTIONS.active_action_bindings = {}
