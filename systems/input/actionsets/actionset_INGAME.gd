extends Node
class_name actionset_INGAME

static func input_gatherer() -> void:
	# basic movement
	ACTION.forward = Input.get_action_strength("Forward")
	ACTION.backward = Input.get_action_strength("Backward")
	ACTION.left = Input.get_action_strength("Left")
	ACTION.right = Input.get_action_strength("Right")
	ACTION.up = Input.get_action_strength("Jump")
	ACTION.down = Input.get_action_strength("Crouch")
	
	# movement modifiers
	if not SETTING.toggleSprint:
		ACTION.sprint = Input.is_action_pressed("Sprint") if not Input.is_action_pressed("Walk") and not Input.is_action_pressed("Crouch") else false
	else:
		ACTION.sprint = not ACTION.sprint if Input.is_action_just_pressed("Sprint") else ACTION.sprint
		ACTION.sprint = false if Input.is_action_pressed("Walk") or Input.is_action_pressed("Crouch") else ACTION.sprint
	
	if not SETTING.toggleWalk:
		ACTION.walk = Input.is_action_pressed("Walk")
	else:
		ACTION.walk = not ACTION.walk if Input.is_action_just_pressed("Walk") else ACTION.walk
		ACTION.walk = false if Input.is_action_pressed("Sprint") or Input.is_action_pressed("Crouch") else ACTION.walk
	
	if not SETTING.toggleCrouch:
		ACTION.crouch = Input.is_action_pressed("Crouch")
	else:
		ACTION.crouch = not ACTION.crouch if Input.is_action_just_pressed("Crouch") else ACTION.crouch
		ACTION.crouch = false if Input.is_action_pressed("Sprint") else ACTION.crouch
	
	ACTION.noclip = not ACTION.noclip if Input.is_action_just_pressed("Noclip") else ACTION.noclip
	
	# the rest
	ACTION.primaryfire = Input.is_action_pressed("Primary Fire")
	ACTION.secondaryfire = Input.is_action_pressed("Secondary Fire")
	ACTION.altfire = Input.is_action_pressed("Alt Fire")
	ACTION.thirdperson = not ACTION.thirdperson if Input.is_action_just_pressed("DebugPerspectiveToggle") else ACTION.thirdperson
	ACTION.pause = Input.is_action_just_pressed("Pause")
	
	# jumps are always buffered regardless of whether autojump is active or not
	if not SETTING.autojump:
		ACTION.jump = Input.is_action_just_pressed("Jump")
	else:
		ACTION.jump = Input.is_action_pressed("Jump") if not Input.is_action_just_pressed("Jump") else Input.is_action_just_pressed("Jump")
	return
