extends Node

@export var number_label:Label

signal activated(player:Node,interactable:Interactable,interact_point:Vector3)
signal deactivated(player:Node,interactable:Interactable,interact_point:Vector3)
signal while_held(player:Node,interactable:Interactable,interact_point:Vector3,mouse_delta:Vector2)
signal analog_value_changed(source:Interactable, value:Variant)

func _ready() -> void:
	activated.connect(_onActivated)
	deactivated.connect(_onDeactivated)
	while_held.connect(_whileHeld)
	analog_value_changed.connect(_onAnalogChanged)
	return

func _onActivated(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	return

func _onDeactivated(player:Node,interactable:Interactable,interact_point:Vector3) -> void:
	return

func _whileHeld(player:Node,interactable:Interactable,interact_point:Vector3,mouse_delta:Vector2) -> void:
	return

func _onAnalogChanged(source:Interactable, value:Variant):
	number_label.text = "%.2f" % value
	return
