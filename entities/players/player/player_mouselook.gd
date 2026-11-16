extends Node
@export var player:RigidBody3D

var magicNumber:float = 45.457 # (def: 45.457) arbitrary number to force mouse sens figures to match source 1's

#########################################################################################################################################

func mouse_handler(event:InputEvent) -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			%headPivot.rotation_degrees.y += (-event.relative.x * SETTINGS.sensitivity) / magicNumber
			%headPivot.rotation_degrees.x += (-event.relative.y * SETTINGS.sensitivity) / magicNumber 
			%headPivot.rotation_degrees.x = clamp(%headPivot.rotation_degrees.x,-90,90)
			
		if Input.is_action_just_pressed("Pause"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseButton and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	return
