extends Node
class_name actionset_INGAME

static func input_gatherer() -> void:
	# basic movement
	ACTIONS.forward = Input.get_action_strength("Move Forward")
	ACTIONS.backward = Input.get_action_strength("Move Backward")
	ACTIONS.left = Input.get_action_strength("Move Left")
	ACTIONS.right = Input.get_action_strength("Move Right")
	ACTIONS.up = Input.get_action_strength("Jump")
	ACTIONS.down = Input.get_action_strength("Crouch")
	
	
	ACTIONS.axisFWDBCK = Input.get_action_strength("Move Forward") - Input.get_action_strength("Move Backward")
	ACTIONS.axisLFTRGT = Input.get_action_strength("Move Left") - Input.get_action_strength("Move Right")
	ACTIONS.axisUPDOWN = Input.get_action_strength("Jump") - Input.get_action_strength("Crouch")
	
	# movement modifiers
	if not SETTINGS.toggle_sprint:
		ACTIONS.sprint = Input.is_action_pressed("Sprint") if not Input.is_action_pressed("Walk") and not Input.is_action_pressed("Crouch") else false
	else:
		ACTIONS.sprint = not ACTIONS.sprint if Input.is_action_just_pressed("Sprint") else ACTIONS.sprint
		ACTIONS.sprint = false if Input.is_action_pressed("Walk") or Input.is_action_pressed("Crouch") else ACTIONS.sprint
	
	if not SETTINGS.toggle_walk:
		ACTIONS.walk = Input.is_action_pressed("Walk")
	else:
		ACTIONS.walk = not ACTIONS.walk if Input.is_action_just_pressed("Walk") else ACTIONS.walk
		ACTIONS.walk = false if Input.is_action_pressed("Sprint") or Input.is_action_pressed("Crouch") else ACTIONS.walk
	
	if not SETTINGS.toggle_crouch:
		ACTIONS.crouch = Input.is_action_pressed("Crouch")
	else:
		ACTIONS.crouch = not ACTIONS.crouch if Input.is_action_just_pressed("Crouch") else ACTIONS.crouch
		ACTIONS.crouch = false if Input.is_action_pressed("Sprint") else ACTIONS.crouch
	
	ACTIONS.noclip = not ACTIONS.noclip if Input.is_action_just_pressed("Noclip") else ACTIONS.noclip
	
	# the rest
	ACTIONS.primaryfire = Input.is_action_pressed("Primary Fire")
	
	if not SETTINGS.toggle_aim:
		ACTIONS.secondaryfire = Input.is_action_pressed("Secondary Fire")
	else:
		ACTIONS.secondaryfire = not ACTIONS.secondaryfire if Input.is_action_just_pressed("Secondary Fire") else ACTIONS.secondaryfire
	
	ACTIONS.altfire = Input.is_action_pressed("Alt Fire")
	ACTIONS.interact = Input.is_action_just_pressed("Interact")
	ACTIONS.interact_held = Input.is_action_pressed("Interact")
	ACTIONS.zoomin = Input.is_action_just_pressed("Zoom In")
	ACTIONS.zoomout = Input.is_action_just_pressed("Zoom Out")
	ACTIONS.thirdperson = not ACTIONS.thirdperson if Input.is_action_just_pressed("DebugPerspectiveToggle") else ACTIONS.thirdperson
	ACTIONS.pause = Input.is_action_just_pressed("Pause")
	
	# jumps are always buffered regardless of whether autojump is active or not
	if not SETTINGS.autojump:
		ACTIONS.jump = Input.is_action_just_pressed("Jump")
	else:
		ACTIONS.jump = Input.is_action_pressed("Jump") if not Input.is_action_just_pressed("Jump") else Input.is_action_just_pressed("Jump")
	return
