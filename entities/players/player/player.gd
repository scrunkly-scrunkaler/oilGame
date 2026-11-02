extends RigidBody3D

### player dimensions and other attributes ###

# the player's collision hull is made from a custom "gem" collision shape, which is effectively a cylinder with a pointed tip at each end.
var playerHeight:float = 1.75 				# (def: 1.75) the total height of the player's collision hull (in meters)
var playerWidth:float = 0.50 				# (def: 0.50) the total width of the player's collision hull (in meters)
var playerSides:int = 12					# (def: 12.0) the total number of sides of the player's collision hull
var playerTipAngle:float = 25				# (def: 25.0) the angle of the tips of the player's collision hull (in degrees, with respect to a horitzontal plane)

var playerMass:float = 60					# (def: 60.0) the mass of the player's rigidbody (in kilograms)

var playerCrouchHeightCoef:float = 0.70 	# (def: 0.70) the coefficient of the player's total height that the player shrinks to while crouching
var playerCrouchSpeed:float = 8				# (def: 8.00) the rate at which the player transitions from standing to crouching, and vice-versa

var playerHeadEyesHeightCoef:float = 0.94	# (def: 0.94) the coefficient of the player's total height upon which the camera is positioned
var playerHeadOffsetX:float = 0.00			# (def: 0.00) the left/right offset from center upon which the camera is positioned (in meters)
var playerHeadOffsetY:float = 0.00			# (def: 0.00) the up/down offset from center upon which the camera is positioned (in meters)
var playerHeadOffsetZ:float = 0.00			# (def: 0.00) the forward/backward offset from center upon which the camera is positioned (in meters)

var playerTPPOffsetX:float = 0.00			# (def: 0.00) the left/right offset from center while in debug TPP mode (in meters)
var playerTPPOffsetY:float = -0.25			# (def: -0.25) the up/down offset from center while in debug TPP mode (in meters)
var playerTPPOffsetZ:float = 2.00			# (def: 2.00) the forward/backward offset from center while in debug TPP mode (in meters)
var playerTPPTransitionSpeed:float = 0.10	# (def: 0.10) the rate at which the camera transitions between perspectives

var playerStepHeightCoef:float = 0.30		# (def: 0.30) the coefficient of the player's total height that the player will automatically step up or down to when encountering uneven terrain (eg. stairs)

### player physics ###

var physBaseGravity:float = 15.72			# (def: 15.72) the world gravity for the scene

var physBaseGroundSpeed:float = 5.72		# (def: 5.72) the base maximum speed the player will accelerate to under their own power while on the ground (in meters per second)
var physBaseGroundAccelCoef:float = 10		# (def: 10.0) the base accelerative rate under which the player will aproach the target speed while on the ground. Must be greater than decel value.
var physBaseGroundDecelCoef:float = 6		# (def: 6.00) the base decelerative rate under which the player will stop moving while on the ground.
var physBaseAirSpeed:float = 0.572			# (def: 0.572) the base maximum speed the player will accelerate to under their own power while in the air (in meters per second)
var physBaseAirAccelCoef:float = 3			# (def: 10.0) the base accelerative rate under which the player will aproach the target speed while in the air. Must be greater than decel value.
var physBaseAirDecelCoef:float = 0			# (def: 0.00) the base decelerative rate under which the player will stop moving while in the air.
var physBaseSwimSpeed:float = 4.00			# (def: 4.00) the base maximum speed the player will accelerate to under their own power while swimming (in meters per second)
var physBaseSwimAccelCoef:float = 5			# (def: 5.00) the base accelerative rate under which the player will aproach the target speed while swimming. Must be greater than decel value.
var physBaseSwimDecelCoef:float = 5			# (def: 5.00) the base decelerative rate under which the player will stop moving while swimming.
var physBaseNoclipSpeed:float = 16.0		# (def: 16.0) the base maximum speed the player will accelerate to under their own power while noclipping (in meters per second)
var physBaseNoclipAccelCoef:float = 10		# (def: 10.0) the base accelerative rate under which the player will aproach the target speed while noclipping. Must be greater than decel value.
var physBaseNoclipDecelCoef:float = 6		# (def: 6.00) the base decelerative rate under which the player will stop moving while noclipping.

var physGroundMinDecelSpeed:float = 1.91	# (def: 1.91) the minimum speed at which the player can travel before decelerative forces become stronger than usual. Think of this as the player "catching their footing" as they slide to a stop. (in meters per second).

var physSlopeSpeedupCoef:float = 1.00		# (def: 1.00) the maximum speedup the player will experience when descending a walkable slope.
var physSlopeSlowdownCoef:float = 0.75		# (def: 0.75) the maximum slowdown the player will experience when ascending a walkable slope.

var physBaseJumpImpulse:float = 5.39		# (def: 5.39) the base impulse force applied to the player during a jump (in meters per second)
var physJumpCooldownTime:float = 0.15		# (def: 0.15) how long after initiating a jump before the player is able to initiate another (in seconds)
var physJumpRecoverTime:float = 0.10		# (def: 0.10) how long after landing from a jump before the player is able to initiate another (in seconds)

var physMaxFloorAng:float = 47.5			# (def: 47.5) the maximum slope angle the player is able to walk on (in degrees)

var physSprintSpeedCoef:float = 1.40		# (def: 1.40) the coefficient of the player's base movespeed applied while the player is sprinting
var physCrouchSpeedCoef:float = 0.40		# (def: 0.40) the coefficient of the player's base movespeed applied while the player is crouching
var physWalkSpeedCoef:float = 0.50			# (def: 0.50) the coefficient of the player's base movespeed applied while the player is walking
var physSlowCrouchSpeedCoef:float = 0.25	# (def: 0.25) the coefficient of the player's base movespeed applied while the player is slow-crouching

var physStepHeightPID = PID.new(150,0,15)	# (def: 150,0,15) the player's "hover" height is managed by a PID loop. Don't touch this unless you know what you're doing.
var physStepRayHeightCoef = 2				# (def: 2.00) a coefficient used to determine the length of the player's legRays. Don't touch this unless you know what you're doing.
var physStepRayRadiusTrim = -0.04			# (def: -0.04) how far to bring the player's legRays in from the edge of the player's collision shape.
var physStepTargetHeightCoef = 0.50			# (def: 0.50) a coefficient of the legRays' total breadth which acts as the target height for physStepHeightPID
var physStepTargetHeightTrim = 0.105		# (def: 0.105) an additional "trim" value meant to adjust for the unavoidable "slop" introduced by using a PID loop without an integral value. Added on top of physStepTargetHeightCoef.
var physSlopeRepelForce = 120				# (def: 10.0) the scaling force that pushes the player away from surfaces that exceed the player's physMaxFloorAng. 

### adjustables ###

@export_range(0.10,6.00,0.01,"or_greater") var mouseSens:float = 1.8 # (def: 1.8) mouse sensitivity (equivalent to Source 1 w/ raw input)
@export_range(50,90,1) var cameraFOV:float = 74 # (def: 74) the player viewport's field of view (measured vertically, not horizontally)
@export var autojump:bool = false # (def: false) auto-bhop while true

### inputs ###

var inputMoveDirRaw:Vector3 = Vector3.ZERO	# the player's raw movement inputs
var inputMoveDir2D:Vector3 = Vector3.ZERO	# the player's normalized movement inputs (4DoF, WASD only)
var inputMoveDir3D:Vector3 = Vector3.ZERO	# the player's normalized movement inputs (6DoF, WASD+up/down)
var inputCamX:Vector3 = Vector3.ZERO
var inputCamY:Vector3 = Vector3.ZERO
var inputCamZ:Vector3 = Vector3.ZERO
var inputSprint:bool = false
var inputCrouch:bool = false
var inputWalk:bool = false
var inputJump:bool = false
var inputNoclip:bool = false
var inputPerspectiveToggle:bool = false
var inputPause:bool = false

#########################################################################################################################################
### ENGINE CALLBACKS ###
#########################################################################################################################################

func _ready() -> void:
	# set gravity
	PhysicsServer3D.area_set_param(get_viewport().find_world_3d().space, PhysicsServer3D.AREA_PARAM_GRAVITY, physBaseGravity)
	# build out the player
	_player_assembly()
	return

func _unhandled_input(event:InputEvent) -> void:
	# mouselook (this is probably temp)
	_mouse_handler(event)
	return

func _process(delta:float) -> void:
	_unbuffered_input_gatherer()
	_buffered_input_gatherer()
	_debug_tpp_transitioner(delta)
	return

func _physics_process(delta:float) -> void:
	_buffered_input_resetter()
	return

#########################################################################################################################################
### READY ###
#########################################################################################################################################

func _player_assembly() -> void:
	self.mass = playerMass
	%headEyes.fov = cameraFOV
	
	# position the player's head and eyes.
	%headYaw.position.x = 0
	%headYaw.position.y = playerHeight * playerHeadEyesHeightCoef
	%headYaw.position.z = 0
	
	%headPitch.position.x = playerHeadOffsetX
	%headPitch.position.y = 0
	%headPitch.position.z = 0
	
	%headEyes.position.x = 0
	%headEyes.position.y = playerHeadOffsetY
	%headEyes.position.z = playerHeadOffsetZ
	
	# create and position the player's numerous collision hulls
	var apothem:float = (playerWidth / 2) * cos(PI / playerSides)
	var tip_height:float = tan(deg_to_rad(playerTipAngle)) * apothem
	var standHullHeight = playerHeight - (playerHeight * playerStepHeightCoef) + tip_height
	var crouchHullHeight = (playerHeight * playerCrouchHeightCoef) - (playerHeight * playerStepHeightCoef) + tip_height
	var uncrouchHullHeight = playerHeight - (playerHeight * playerCrouchHeightCoef) + (tip_height * 2)
	%standHull.disabled = false
	%standHull.shape = mathUtils.create_custom_gem_shape(
		standHullHeight,
		playerWidth / 2,
		playerSides,
		playerTipAngle
	)
	%standHull.position.x = 0
	%standHull.position.y = (playerHeight * playerStepHeightCoef) + (standHullHeight  / 2) - tip_height
	%standHull.position.z = 0
	%standHull.shape.margin = 0
	
	%crouchHull.disabled = false
	%crouchHull.shape = mathUtils.create_custom_gem_shape(
		crouchHullHeight,
		playerWidth / 2,
		playerSides,
		playerTipAngle
	)
	%crouchHull.position.x = 0
	%crouchHull.position.y = (playerHeight * playerStepHeightCoef) + (crouchHullHeight / 2) - tip_height
	%crouchHull.position.z = 0
	%crouchHull.shape.margin = 0
	
	%uncrouchHull.enabled = true
	%uncrouchHull.shape = mathUtils.create_custom_gem_shape(
		uncrouchHullHeight,
		playerWidth / 2,
		playerSides,
		playerTipAngle
	)
	%uncrouchHull.position.x = 0
	%uncrouchHull.position.y = playerHeight - (uncrouchHullHeight / 2)
	%uncrouchHull.position.z = 0
	
	return

### HELPER FUNCTIONS ####################################################################################################################

#########################################################################################################################################
### UNHANDLED INPUT ###
#########################################################################################################################################

func _mouse_handler(event:InputEvent) -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			%headYaw.rotation_degrees.y += (-event.relative.x * mouseSens)/45.457 # arbitrary number to force mouse sens figures to match source 1's
			%headPitch.rotation_degrees.x += (-event.relative.y * mouseSens)/45.457 # arbitrary number to force mouse sens figures to match source 1's
			%headPitch.rotation_degrees.x = clamp(%headPitch.rotation_degrees.x,-90,90)
			
		if inputPause:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseButton and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	return

#########################################################################################################################################
### PROCESS ###
#########################################################################################################################################

func _unbuffered_input_gatherer() -> void:
	if Input.is_action_just_pressed("DebugPerspectiveToggle"): inputPerspectiveToggle = not inputPerspectiveToggle
	if Input.is_action_pressed("Pause"): inputPause = true
	else:
		inputPause = false
	return

func _buffered_input_gatherer() -> void:
	# for inputs that need to run every physics tick.
	return

func _debug_tpp_transitioner(delta:float) -> void:
	var playerTPPOffset:Vector3 = Vector3(playerTPPOffsetX,playerTPPOffsetY,playerTPPOffsetZ)
	if inputPerspectiveToggle:
		%headEyes.position = mathUtils.lerp_toward(%headEyes.position,playerTPPOffset,playerTPPTransitionSpeed,playerTPPOffset*0.9)
	else:
		%headEyes.position = mathUtils.lerp_toward(%headEyes.position,Vector3.ZERO,playerTPPTransitionSpeed,playerTPPOffset*0.1)
	return

#########################################################################################################################################
### PHYSICS PROCESS ###
#########################################################################################################################################

func _buffered_input_resetter() -> void:
	return
