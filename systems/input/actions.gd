extends Node

var DEFAULT_ACTION_STATES:Dictionary = {}
var active_action_bindings: Dictionary[StringName, StringName] = {}

#########################################################################################################################################
### ALL ACTIONS ###
#########################################################################################################################################

@export var axisFWDBCK:float = 0.0
@export var axisLFTRGT:float = 0.0
@export var axisUPDOWN:float = 0.0

@export var forward:float = 0.0
@export var backward:float = 0.0
@export var left:float = 0.0
@export var right:float = 0.0
@export var up:float = 0.0
@export var down:float = 0.0
@export var jump:bool = false
@export var crouch:bool = false
@export var sprint:bool = false
@export var walk:bool = false
@export var noclip:bool = false
@export var primaryfire:bool = false
@export var secondaryfire:bool = false
@export var altfire:bool = false
@export var interact:bool = false
@export var zoomin:bool = false
@export var zoomout:bool = false
@export var thirdperson:bool = false
@export var pause:bool = false
@export var unpause:bool = false

@export var ui_up:bool = false
@export var ui_down:bool = false
@export var ui_left:bool = false
@export var ui_right:bool = false
@export var ui_select:bool = false
@export var ui_back:bool = false
@export var ui_tableft:bool = false
@export var ui_tabright:bool = false
@export var cutscene_skip:bool = false

#########################################################################################################################################
### ENGINE CALLBACKS ###
#########################################################################################################################################

func _ready() -> void:
	_get_defaults()
	return

### HELPER FUNCTIONS ###

func _get_defaults() -> void:
	for property:Dictionary in get_script().get_script_property_list():
		if property["usage"] & PROPERTY_USAGE_EDITOR:
			DEFAULT_ACTION_STATES[property["name"]] = get(property["name"])
	return

#########################################################################################################################################
### CALLABLES ###
#########################################################################################################################################

func just_pressed(action: StringName) -> bool:
	var binding: StringName = active_action_bindings.get(action, &"")
	return binding != &"" and Input.is_action_just_pressed(binding)

func just_released(action: StringName) -> bool:
	var binding: StringName = active_action_bindings.get(action, &"")
	return binding != &"" and Input.is_action_just_released(binding)

func reset_all() -> void:
	for property:StringName in DEFAULT_ACTION_STATES:
		set(property, DEFAULT_ACTION_STATES[property])
