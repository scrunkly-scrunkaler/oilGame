extends Node
class_name actionset_INGAME

static func input_gatherer() -> void:
	# basic movement
	ACTIONS.forward = Input.get_action_strength("Forward")
	ACTIONS.backward = Input.get_action_strength("Backward")
	ACTIONS.left = Input.get_action_strength("Left")
	ACTIONS.right = Input.get_action_strength("Right")
	ACTIONS.up = Input.get_action_strength("Jump")
	ACTIONS.down = Input.get_action_strength("Crouch")
	
	# movement modifiers
	if not SETTINGS.toggleSprint:
		ACTIONS.sprint = Input.is_action_pressed("Sprint") if not Input.is_action_pressed("Walk") and not Input.is_action_pressed("Crouch") else false
	else:
		ACTIONS.sprint = not ACTIONS.sprint if Input.is_action_just_pressed("Sprint") else ACTIONS.sprint
		ACTIONS.sprint = false if Input.is_action_pressed("Walk") or Input.is_action_pressed("Crouch") else ACTIONS.sprint
	
	if not SETTINGS.toggleWalk:
		ACTIONS.walk = Input.is_action_pressed("Walk")
	else:
		ACTIONS.walk = not ACTIONS.walk if Input.is_action_just_pressed("Walk") else ACTIONS.walk
		ACTIONS.walk = false if Input.is_action_pressed("Sprint") or Input.is_action_pressed("Crouch") else ACTIONS.walk
	
	if not SETTINGS.toggleCrouch:
		ACTIONS.crouch = Input.is_action_pressed("Crouch")
	else:
		ACTIONS.crouch = not ACTIONS.crouch if Input.is_action_just_pressed("Crouch") else ACTIONS.crouch
		ACTIONS.crouch = false if Input.is_action_pressed("Sprint") else ACTIONS.crouch
	
	ACTIONS.noclip = not ACTIONS.noclip if Input.is_action_just_pressed("Noclip") else ACTIONS.noclip
	
	# the rest
	ACTIONS.primaryfire = Input.is_action_pressed("Primary Fire")
	ACTIONS.secondaryfire = Input.is_action_pressed("Secondary Fire")
	ACTIONS.altfire = Input.is_action_pressed("Alt Fire")
	ACTIONS.thirdperson = not ACTIONS.thirdperson if Input.is_action_just_pressed("DebugPerspectiveToggle") else ACTIONS.thirdperson
	ACTIONS.pause = Input.is_action_just_pressed("Pause")
	
	# jumps are always buffered regardless of whether autojump is active or not
	if not SETTINGS.autojump:
		ACTIONS.jump = Input.is_action_just_pressed("Jump")
	else:
		ACTIONS.jump = Input.is_action_pressed("Jump") if not Input.is_action_just_pressed("Jump") else Input.is_action_just_pressed("Jump")
	return
