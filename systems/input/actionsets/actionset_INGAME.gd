extends Node
class_name actionset_INGAME

const ACTION_BINDINGS: Dictionary[StringName, StringName] = {
	&"forward": &"Move Forward",
	&"backward": &"Move Backward",
	&"left": &"Move Left",
	&"right": &"Move Right",
	&"up": &"Jump",
	&"down": &"Crouch",
	&"sprint": &"Sprint",
	&"walk": &"Walk",
	&"crouch": &"Crouch",
	&"noclip": &"Noclip",
	&"primaryfire": &"Primary Fire",
	&"secondaryfire": &"Secondary Fire",
	&"altfire": &"Alt Fire",
	&"interact": &"Interact",
	&"zoomin": &"Zoom In",
	&"zoomout": &"Zoom Out",
	&"thirdperson": &"DebugPerspectiveToggle",
	&"pause": &"Pause",
	&"jump": &"Jump",
}

static func input_gatherer() -> void:
	# basic movement
	ACTIONS.forward = Input.get_action_strength(ACTION_BINDINGS.forward)
	ACTIONS.backward = Input.get_action_strength(ACTION_BINDINGS.backward)
	ACTIONS.left = Input.get_action_strength(ACTION_BINDINGS.left)
	ACTIONS.right = Input.get_action_strength(ACTION_BINDINGS.right)
	ACTIONS.up = Input.get_action_strength(ACTION_BINDINGS.up)
	ACTIONS.down = Input.get_action_strength(ACTION_BINDINGS.down)
	
	
	ACTIONS.axisFWDBCK = Input.get_action_strength(ACTION_BINDINGS.forward) - Input.get_action_strength(ACTION_BINDINGS.backward)
	ACTIONS.axisLFTRGT = Input.get_action_strength(ACTION_BINDINGS.left) - Input.get_action_strength(ACTION_BINDINGS.right)
	ACTIONS.axisUPDOWN = Input.get_action_strength(ACTION_BINDINGS.up) - Input.get_action_strength(ACTION_BINDINGS.down)
	
	# movement modifiers
	if not SETTINGS.toggle_sprint:
		ACTIONS.sprint = Input.is_action_pressed(ACTION_BINDINGS.sprint) if not Input.is_action_pressed(ACTION_BINDINGS.walk) and not Input.is_action_pressed(ACTION_BINDINGS.crouch) else false
	else:
		ACTIONS.sprint = not ACTIONS.sprint if ACTIONS.just_pressed(&"sprint") else ACTIONS.sprint
		ACTIONS.sprint = false if Input.is_action_pressed(ACTION_BINDINGS.walk) or Input.is_action_pressed(ACTION_BINDINGS.crouch) else ACTIONS.sprint
	
	if not SETTINGS.toggle_walk:
		ACTIONS.walk = Input.is_action_pressed(ACTION_BINDINGS.walk)
	else:
		ACTIONS.walk = not ACTIONS.walk if ACTIONS.just_pressed(&"walk") else ACTIONS.walk
		ACTIONS.walk = false if Input.is_action_pressed(ACTION_BINDINGS.sprint) or Input.is_action_pressed(ACTION_BINDINGS.crouch) else ACTIONS.walk
	
	if not SETTINGS.toggle_crouch:
		ACTIONS.crouch = Input.is_action_pressed(ACTION_BINDINGS.crouch)
	else:
		ACTIONS.crouch = not ACTIONS.crouch if ACTIONS.just_pressed(&"crouch") else ACTIONS.crouch
		ACTIONS.crouch = false if Input.is_action_pressed(ACTION_BINDINGS.sprint) else ACTIONS.crouch
	
	ACTIONS.noclip = not ACTIONS.noclip if ACTIONS.just_pressed(&"noclip") else ACTIONS.noclip
	
	# the rest
	ACTIONS.primaryfire = Input.is_action_pressed(ACTION_BINDINGS.primaryfire)
	
	if not SETTINGS.toggle_aim:
		ACTIONS.secondaryfire = Input.is_action_pressed(ACTION_BINDINGS.secondaryfire)
	else:
		ACTIONS.secondaryfire = not ACTIONS.secondaryfire if ACTIONS.just_pressed(&"secondaryfire") else ACTIONS.secondaryfire
	
	ACTIONS.altfire = Input.is_action_pressed(ACTION_BINDINGS.altfire)
	
	ACTIONS.interact = Input.is_action_pressed(ACTION_BINDINGS.interact)
	
	ACTIONS.zoomin =  Input.is_action_pressed(ACTION_BINDINGS.zoomin)
	
	ACTIONS.zoomout =  Input.is_action_pressed(ACTION_BINDINGS.zoomout)
	
	ACTIONS.thirdperson = not ACTIONS.thirdperson if ACTIONS.just_pressed(&"thirdperson") else ACTIONS.thirdperson
	
	ACTIONS.pause =  Input.is_action_pressed(ACTION_BINDINGS.pause)
	
	# jumps are always buffered regardless of whether autojump is active or not
	if not SETTINGS.autojump:
		ACTIONS.jump = ACTIONS.just_pressed(&"jump")
	else:
		ACTIONS.jump = ACTIONS.just_pressed(&"jump") or Input.is_action_pressed(ACTION_BINDINGS.jump)
	return
