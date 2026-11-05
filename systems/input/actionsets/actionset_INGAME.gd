extends Node
class_name actionset_INGAME

static func input_gatherer() -> void:
	action.forward = Input.get_action_strength("Forward")
	action.backward = Input.get_action_strength("Backward")
	action.left = Input.get_action_strength("Left")
	action.right = Input.get_action_strength("Right")
	action.up = Input.get_action_strength("Jump")
	action.down = Input.get_action_strength("Crouch")
	
	# jumps are always buffered regardless of whether autojump is active or not
	if not setting.autojump:
		action.jump = Input.is_action_just_pressed("Jump")
	else:
		action.Jump = Input.is_action_pressed("Jump") if not Input.is_action_just_pressed("Jump") else Input.is_action_just_pressed("Jump")
	
	# movement modifiers
	if not setting.toggleSprint:
		action.sprint = Input.is_action_pressed("Sprint") if action.forward >= 0.70 and not Input.is_action_pressed("Walk") and not Input.is_action_pressed("Crouch") else false
	else:
		action.sprint = not action.sprint if Input.is_action_just_pressed("Sprint") else action.sprint
		action.sprint = false if action.forward < 0.70 or Input.is_action_pressed("Walk") or Input.is_action_pressed("Crouch") else action.sprint
	
	if not setting.toggleWalk:
		action.walk = Input.is_action_pressed("Walk")
	else:
		action.walk = not action.walk if Input.is_action_just_pressed("Walk") else action.walk
		action.walk = false if Input.is_action_pressed("Sprint") or Input.is_action_pressed("Crouch") else action.walk
	
	if not setting.toggleCrouch:
		action.crouch = Input.is_action_pressed("Crouch")
	else:
		action.crouch = not action.crouch if Input.is_action_just_pressed("Crouch") else action.crouch
		action.crouch = false if Input.is_action_pressed("Sprint") else action.crouch
	
	action.noclip = not action.noclip if Input.is_action_just_pressed("Noclip") else action.noclip
	
	# actions
	action.PrimaryFire = Input.is_action_pressed("Primary Fire")
	action.SecondaryFire = Input.is_action_pressed("Secondary Fire")
	return
