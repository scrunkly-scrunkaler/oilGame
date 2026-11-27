extends Node3D

const CAMERA_OFFSET = Vector3(9, 11, 15)

@onready var platform: RigidBody3D = $Platform
@onready var forward_button: Activatable = $Platform/fwd
@onready var backward_button: Activatable = $Platform/bck
@onready var left_button: Activatable = $Platform/lft
@onready var right_button: Activatable = $Platform/rgt
@onready var local_crate: RigidBody3D = $Platform/LocalPhysics/LocalCrate
@onready var crate_visual: MeshInstance3D = $Platform/LocalCrateVisual
@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
	camera.position = platform.position + CAMERA_OFFSET
	camera.look_at(platform.position)

func _physics_process(_delta: float) -> void:
	forward_button.set_value(float(Input.is_physical_key_pressed(KEY_W)))
	backward_button.set_value(float(Input.is_physical_key_pressed(KEY_S)))
	left_button.set_value(float(Input.is_physical_key_pressed(KEY_A)))
	right_button.set_value(float(Input.is_physical_key_pressed(KEY_D)))

	# Both transforms are relative to the deck, in different physics worlds.
	crate_visual.transform = local_crate.transform
	camera.position = platform.position + CAMERA_OFFSET

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_R:
		get_tree().reload_current_scene()
