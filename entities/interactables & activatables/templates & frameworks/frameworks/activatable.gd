extends Node3D
class_name Activatable
## "Activatables" are simple. They do a thing when you activate them. The thing can be whatever you want, defined in a custom script.
## How do you activate them? With an Interactable.

signal activated(player:Node,source:Interactable,interact_point:Vector3)
signal deactivated(player:Node,source:Interactable,interact_point:Vector3)
signal while_held(player:Node,source:Interactable,interact_point:Vector3,mouse_delta:Vector2)
signal analog_value_changed(source:Interactable, value:Variant)

## Behavior nodes and other objects that receive this object's events.
@export var targets:Array[Node]

var is_active:bool = false

func _ready() -> void:
	activated.connect(_onActivate)
	deactivated.connect(_onDeactivate)
	while_held.connect(_whileHeld)
	analog_value_changed.connect(_onAnalogChange)
	_initialize_state.call_deferred()
	return

func _onActivate(player:Node,source:Interactable,interact_point:Vector3) -> void:
	is_active = true
	_activate_targets(player,source,interact_point)
	return

func _onDeactivate(player:Node,source:Interactable,interact_point:Vector3) -> void:
	is_active = false
	_deactivate_targets(player,source,interact_point)
	return

func _whileHeld(player:Node,source:Interactable,interact_point:Vector3,mouse_delta:Vector2) -> void:
	for target in targets:
		if not is_instance_valid(target) or target == self:
			continue
		# Manipulatable targets are lock controls, not remote player grabs.
		if target is Manipulatable:
			continue
		if target.has_signal("while_held"):
			target.emit_signal("while_held",player,source,interact_point,mouse_delta)
	return

func _onAnalogChange(source:Interactable, value:Variant) -> void:
	for target in targets:
		if is_instance_valid(target) and target != self and target.has_signal("analog_value_changed"):
			target.emit_signal("analog_value_changed",source,value)
	return

### HELPER FUNCTIONS ###

func _activate_targets(player:Node,source:Interactable,interact_point:Vector3) -> void:
	for target in targets:
		if not is_instance_valid(target) or target == self:
			continue
		if target is Manipulatable:
			target.locked = true
		elif target is Interactable:
			target.interacted.emit(true,player,interact_point)
		elif target.has_signal("activated"):
			target.emit_signal("activated",player,source,interact_point)
	return

func _deactivate_targets(player:Node,source:Interactable,interact_point:Vector3) -> void:
	for target in targets:
		if not is_instance_valid(target) or target == self:
			continue
		if target is Manipulatable:
			target.locked = false
		elif target is Interactable:
			target.interacted.emit(false,player,interact_point)
		elif target.has_signal("deactivated"):
			target.emit_signal("deactivated",player,source,interact_point)
	return

func _initialize_state() -> void:
	deactivated.emit(null, null, global_position)
	return
