extends Node
class_name actionset_INGAME

static func input_gatherer() -> void:
	# basic movement
	ACTIONS.forward_pressed = Input.is_action_just_pressed("Move Forward")
	ACTIONS.forward = Input.get_action_strength("Move Forward")
	ACTIONS.forward_released = Input.is_action_just_released("Move Forward")
	ACTIONS.backward_pressed = Input.is_action_just_pressed("Move Backward")
	ACTIONS.backward = Input.get_action_strength("Move Backward")
	ACTIONS.backward_released = Input.is_action_just_released("Move Backward")
	ACTIONS.left_pressed = Input.is_action_just_pressed("Move Left")
	ACTIONS.left = Input.get_action_strength("Move Left")
	ACTIONS.left_released = Input.is_action_just_released("Move Left")
	ACTIONS.right_pressed = Input.is_action_just_pressed("Move Right")
	ACTIONS.right = Input.get_action_strength("Move Right")
	ACTIONS.right_released = Input.is_action_just_released("Move Right")
	ACTIONS.up_pressed = Input.is_action_just_pressed("Jump")
	ACTIONS.up = Input.get_action_strength("Jump")
	ACTIONS.up_released = Input.is_action_just_released("Jump")
	ACTIONS.down_pressed = Input.is_action_just_pressed("Crouch")
	ACTIONS.down = Input.get_action_strength("Crouch")
	ACTIONS.down_released = Input.is_action_just_released("Crouch")
	
	
	ACTIONS.axisFWDBCK = Input.get_action_strength("Move Forward") - Input.get_action_strength("Move Backward")
	ACTIONS.axisLFTRGT = Input.get_action_strength("Move Left") - Input.get_action_strength("Move Right")
	ACTIONS.axisUPDOWN = Input.get_action_strength("Jump") - Input.get_action_strength("Crouch")
	
	# movement modifiers
	ACTIONS.sprint_pressed = Input.is_action_just_pressed("Sprint")
	if not SETTINGS.toggle_sprint:
		ACTIONS.sprint = Input.is_action_pressed("Sprint") if not Input.is_action_pressed("Walk") and not Input.is_action_pressed("Crouch") else false
	else:
		ACTIONS.sprint = not ACTIONS.sprint if ACTIONS.sprint_pressed else ACTIONS.sprint
		ACTIONS.sprint = false if Input.is_action_pressed("Walk") or Input.is_action_pressed("Crouch") else ACTIONS.sprint
	ACTIONS.sprint_released = Input.is_action_just_released("Sprint")
	
	ACTIONS.walk_pressed = Input.is_action_just_pressed("Walk")
	if not SETTINGS.toggle_walk:
		ACTIONS.walk = Input.is_action_pressed("Walk")
	else:
		ACTIONS.walk = not ACTIONS.walk if ACTIONS.walk_pressed else ACTIONS.walk
		ACTIONS.walk = false if Input.is_action_pressed("Sprint") or Input.is_action_pressed("Crouch") else ACTIONS.walk
	ACTIONS.walk_released = Input.is_action_just_released("Walk")
	
	ACTIONS.crouch_pressed = Input.is_action_just_pressed("Crouch")
	if not SETTINGS.toggle_crouch:
		ACTIONS.crouch = Input.is_action_pressed("Crouch")
	else:
		ACTIONS.crouch = not ACTIONS.crouch if ACTIONS.crouch_pressed else ACTIONS.crouch
		ACTIONS.crouch = false if Input.is_action_pressed("Sprint") else ACTIONS.crouch
	ACTIONS.crouch_released = Input.is_action_just_released("Crouch")
	
	ACTIONS.noclip_pressed = Input.is_action_just_pressed("Noclip")
	ACTIONS.noclip = not ACTIONS.noclip if ACTIONS.noclip_pressed else ACTIONS.noclip
	ACTIONS.noclip_released = Input.is_action_just_released("Noclip")
	
	# the rest
	ACTIONS.primaryfire_pressed = Input.is_action_just_pressed("Primary Fire")
	ACTIONS.primaryfire = Input.is_action_pressed("Primary Fire")
	ACTIONS.primaryfire_released = Input.is_action_just_released("Primary Fire")
	
	ACTIONS.secondaryfire_pressed = Input.is_action_just_pressed("Secondary Fire")
	if not SETTINGS.toggle_aim:
		ACTIONS.secondaryfire = Input.is_action_pressed("Secondary Fire")
	else:
		ACTIONS.secondaryfire = not ACTIONS.secondaryfire if ACTIONS.secondaryfire_pressed else ACTIONS.secondaryfire
	ACTIONS.secondaryfire_released = Input.is_action_just_released("Secondary Fire")
	
	ACTIONS.altfire_pressed = Input.is_action_just_pressed("Alt Fire")
	ACTIONS.altfire = Input.is_action_pressed("Alt Fire")
	ACTIONS.altfire_released = Input.is_action_just_released("Alt Fire")
	
	ACTIONS.interact_pressed = Input.is_action_just_pressed("Interact")
	ACTIONS.interact = Input.is_action_pressed("Interact")
	ACTIONS.interact_released = Input.is_action_just_released("Interact")
	
	ACTIONS.zoomin_pressed = Input.is_action_just_pressed("Zoom In")
	ACTIONS.zoomin =  Input.is_action_pressed("Zoom In")
	ACTIONS.zoomin_released = Input.is_action_just_released("Zoom In")
	
	ACTIONS.zoomout_pressed = Input.is_action_just_pressed("Zoom Out")
	ACTIONS.zoomout =  Input.is_action_pressed("Zoom Out")
	ACTIONS.zoomout_released = Input.is_action_just_released("Zoom Out")
	
	ACTIONS.thirdperson_pressed = Input.is_action_just_pressed("DebugPerspectiveToggle")
	ACTIONS.thirdperson = not ACTIONS.thirdperson if ACTIONS.thirdperson_pressed else ACTIONS.thirdperson
	ACTIONS.thirdperson_released = Input.is_action_just_released("DebugPerspectiveToggle")
	
	ACTIONS.pause_pressed = Input.is_action_just_pressed("Pause")
	ACTIONS.pause =  Input.is_action_pressed("Pause")
	ACTIONS.pause_released = Input.is_action_just_released("Pause")
	
	# jumps are always buffered regardless of whether autojump is active or not
	ACTIONS.jump_pressed = Input.is_action_just_pressed("Jump")
	if not SETTINGS.autojump:
		ACTIONS.jump = ACTIONS.jump_pressed
	else:
		ACTIONS.jump = ACTIONS.jump_pressed or Input.is_action_pressed("Jump")
	ACTIONS.jump_released = Input.is_action_just_released("Jump")
	return
