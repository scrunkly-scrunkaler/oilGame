extends Node
@export var player:RigidBody3D
## player_mouselook includes everything pertaining to mouselook. 

var magicNumber:float = 45.457 # (def: 45.457) arbitrary number to force mouse sens figures to match source 1's
enum MOUSE_STATE {LOOK,INTERACT}
var mouseState:MOUSE_STATE = MOUSE_STATE.LOOK:
	set(newState):
		if mouseState != newState:
			var oldState := mouseState
			mouseState = newState
			_on_mousetate_changed(oldState,newState)
var mouse_delta:Vector2 = Vector2.ZERO

#########################################################################################################################################

func mouse_movement(event:InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseButton and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		match mouseState:
			MOUSE_STATE.LOOK:
				if event is InputEventMouseMotion:
					%headPivot.rotation_degrees.y += (-event.relative.x * SETTINGS.sensitivity) / magicNumber
					%headPivot.rotation_degrees.x += (-event.relative.y * SETTINGS.sensitivity) / magicNumber 
					%headPivot.rotation_degrees.x = clamp(%headPivot.rotation_degrees.x,-90,90)
			MOUSE_STATE.INTERACT:
				if event is InputEventMouseMotion:
					mouse_delta -= event.screen_relative
				%headPivot.rotation_degrees.x = clamp(%headPivot.rotation_degrees.x,-90,90)
	return

func mouse_physics_handler() -> void:
	mouse_delta = Vector2.ZERO
	
	if ACTIONS.just_pressed(&"pause"):
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	return

func _on_mousetate_changed(oldState,newState) -> void:
	player.mousestate_changed.emit(oldState,newState)
	match mouseState:
		MOUSE_STATE.LOOK:
			player.entered_mousestate_look.emit(oldState)
		MOUSE_STATE.INTERACT:
			player.entered_mousestate_interact.emit(oldState)
