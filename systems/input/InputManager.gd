extends Node

enum InputState { INGAME, INMENU, INMENU_CONTEXTUAL }
var current_state:InputState = InputState.INGAME

func _ready() -> void:
	process_physics_priority = -100 # Gathering and interpreting player input needs to be the very first thing that happens on every physics tick; Everything else can come later.
	return

func _physics_process(_delta:float) -> void:
	match current_state:
		InputState.INGAME:
			actionset_INGAME.input_gatherer()
		InputState.INMENU:
			actionset_INMENU.input_gatherer()
		InputState.INMENU_CONTEXTUAL:
			actionset_INMENU_CONTEXTUAL.input_gatherer()
	return
