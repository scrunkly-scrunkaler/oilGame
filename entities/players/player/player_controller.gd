extends RigidBody3D
class_name player

### player dimensions and other attributes ###

# the player's collision hull is made from a custom "gem" collision shape, which is effectively a cylinder with a pointed tip at each end.
var playerHeight:float = 1.75 				# (def: 1.75) the total height of the player's collision hull (in meters)
var playerWidth:float = 0.50 				# (def: 0.50) the total width of the player's collision hull (in meters)
var playerSides:int = 8						# (def: 8.0) the total number of sides of the player's collision hull
var playerTipAngle:float = 25				# (def: 25.0) the angle of the tips of the player's collision hull (in degrees, with respect to a horitzontal plane)

var playerMass:float = 60					# (def: 60.0) the mass of the player's rigidbody (in kilograms)

var playerCrouchHeightCoef:float = 0.70 	# (def: 0.70) the coefficient of the player's total height that the player shrinks to while crouching
var playerLowCrouchHeightCoef:float = 0.55	# (def: 0.55) the coefficient of the player's total height that the player shrinks to while low-crouching
var playerCrouchSpeed:float = 8				# (def: 8.00) the rate at which the player transitions from standing to crouching, and vice-versa

var playerSwimHeightCoef:float = 0.80		# (def: 0.80) the coefficient of the player's total height that acts as the threshold for when the player is considered swimming.

var playerHeadEyesHeightCoef:float = 0.94	# (def: 0.94) the coefficient of the player's total height upon which the camera is positioned
var playerHeadOffsetX:float = 0.00			# (def: 0.00) the left/right offset from center upon which the camera is positioned (in meters)
var playerHeadOffsetY:float = 0.00			# (def: 0.00) the up/down offset from center upon which the camera is positioned (in meters)
var playerHeadOffsetZ:float = 0.00			# (def: 0.00) the forward/backward offset from center upon which the camera is positioned (in meters)

var playerTPPOffsetX:float = 0.00			# (def: 0.00) the left/right offset from center while in debug TPP mode (in meters)
var playerTPPOffsetY:float = -0.25			# (def: -0.25) the up/down offset from center while in debug TPP mode (in meters)
var playerTPPOffsetZ:float = 2.00			# (def: 2.00) the forward/backward offset from center while in debug TPP mode (in meters)
var playerTPPTransitionSpeed:float = 13.30	# (def: 13.30) the rate at which the camera transitions between perspectives

var playerStepHeightCoef:float = 0.30		# (def: 0.30) the coefficient of the player's total height that the player will automatically step up or down to when encountering uneven terrain (eg. stairs)

### movement & physics ###

var physBaseGravity:float = 15.72			# (def: 15.72) the world gravity for the scene

var physMaxSpeed:float = 100.0				# (def: 100.0) the maximum speed the player can travel at. This is a hard-coded limit built to lessen the impact of physics bugs and other weird issues.

var physBaseGroundSpeed:float = 5.72		# (def: 5.72) the base maximum speed the player will accelerate to under their own power while on the ground (in meters per second)
var physBaseGroundAccelCoef:float = 10		# (def: 10.0) the base accelerative rate under which the player will aproach the target speed while on the ground. Must be greater than decel value.
var physBaseGroundDecelCoef:float = 6		# (def: 6.00) the base decelerative rate under which the player will stop moving while on the ground.
var physBaseAirSpeed:float = 0.572			# (def: 0.572) the base maximum speed the player will accelerate to under their own power while in the air (in meters per second)
var physBaseAirAccelCoef:float = 3			# (def: 10.0) the base accelerative rate under which the player will aproach the target speed while in the air. Must be greater than decel value.
var physBaseAirDecelCoef:float = 0			# (def: 0.00) the base decelerative rate under which the player will stop moving while in the air.
var physBaseSwimSpeed:float = 2.86			# (def: 2.86) the base maximum speed the player will accelerate to under their own power while swimming (in meters per second)
var physBaseSwimAccelCoef:float = 6			# (def: 5.00) the base accelerative rate under which the player will aproach the target speed while swimming. Must be greater than decel value.
var physBaseSwimDecelCoef:float = 4			# (def: 5.00) the base decelerative rate under which the player will stop moving while swimming.
var physBaseNoclipSpeed:float = 16.0		# (def: 16.0) the base maximum speed the player will accelerate to under their own power while noclipping (in meters per second)
var physBaseNoclipAccelCoef:float = 10		# (def: 10.0) the base accelerative rate under which the player will aproach the target speed while noclipping. Must be greater than decel value.
var physBaseNoclipDecelCoef:float = 6		# (def: 6.00) the base decelerative rate under which the player will stop moving while noclipping.

var physGroundMinDecelSpeed:float = 1.91	# (def: 1.91) the minimum speed at which the player can travel before decelerative forces become stronger than usual. Think of this as the player "catching their footing" as they slide to a stop. (in meters per second).
var physGroundWaterSlowCoef:float = 0.10	# (def: 0.10) the coefficient of the player's current speed that the player slows to when walking in water. This is a scaling value based on how far up the water reaches on the player's body.

var physBaseJumpImpulse:float = 5.39		# (def: 5.39) the base impulse force applied to the player during a jump (in meters per second)
var physJumpCooldownTime:float = 0.25		# (def: 0.15) how long after initiating a jump before the player is able to initiate another (in seconds)
var physJumpRecoverTime:float = 0.25		# (def: 0.10) how long after landing from a jump before the player is able to initiate another (in seconds)

var physMaxFloorAng:float = 47.5			# (def: 47.5) the maximum slope angle the player is able to walk on (in degrees)

var physSprintSpeedCoef:float = 1.40		# (def: 1.40) the coefficient of the player's base movespeed applied while the player is sprinting
var physCrouchSpeedCoef:float = 0.40		# (def: 0.40) the coefficient of the player's base movespeed applied while the player is crouching
var physWalkSpeedCoef:float = 0.50			# (def: 0.50) the coefficient of the player's base movespeed applied while the player is walking
var physLowCrouchSpeedCoef:float = 0.25		# (def: 0.25) the coefficient of the player's base movespeed applied while the player is low-crouching

### stair & slope handling ###

var physStepHeightPID = PID.new(150,0,7.5)	# (def: 150,0,7.5) the player's "hover" height is managed by a PID loop. Don't touch this unless you know what you're doing.
var physStepRadiusTrim = -0.04				# (def: -0.04) how far to bring the stepshapes in from the edge of the player's collision shape.
var physStepTargetHeightCoef = 0.50			# (def: 0.50) a coefficient of the legRays' total breadth which acts as the target height for physStepHeightPID

var physSlopeRepelForce = 150				# (def: 150) the scaling force that pushes the player away from surfaces that exceed the player's physMaxFloorAng. 
var physSlopeSpeedupCoef:float = 0.75		# (def: 1.00) the maximum speedup the player will experience when descending a walkable slope.
var physSlopeSlowdownCoef:float = 0.75		# (def: 0.75) the maximum slowdown the player will experience when ascending a walkable slope.

### extras ###

var zoomMin:float = 1.1						# (def: 1.1) the minimum magnification possible while the player is zooming.
var zoomMax:float = 3.0						# (def: 3.0) the maximum magnification possible while the player is zooming.
var zoomSteps:int = 1						# (def: 1.0) the number of disctinct zoom levels between zoomMin and zoomMax
var zoomSpeed:float = 10.0					# (def: 10.0) the rate at which the player transitions between zoom levels.

var interactReach:float = 1.9			# (def: 1.9) the maximum distance from which the player can interact with an interactable (in meters)
var interactAssistCoef:float = 0.028	# (def: 0.028) the coeffiecient that dictates the size of the player's shapecast interaction assister

var physSwimClingHeightPID = PID.new(50,0,1) # (def: 0,0,0) the player clings to the surface of the water while they're swimming via a PID loop. Dont touch this unless you know what you're doing.
var physSwimClamberStrength:float = 10	# (def: 10.0) the upward impulse applied when the player attempts to clamber out of the water (in meters per second)
var physSwimClamberCooldown:float = 2.0	# (def: 2.0) the cooldown period before another clamber can be attempted (in seconds)

### intermediaries ###

var legRays:Dictionary = {
	"IDs":([]),
	"shortest ray":1,
	"average normal":Vector3(0,0,0),
	"virtual normal":Vector3(0,0,0),
	"contacts":{},
	"surface velocity":Vector3(0,0,0)
}
enum MOVEMENT_STATE {GROUNDED, AERIAL, SWIMMING, TREADING, NOCLIP, NONE}
enum STANCE_STATE {CROUCHED, LOWCROUCHED, NONE}
enum JUMP_STATE {JUMPING, LANDING, NONE}
enum ZOOM_STATE {ZOOMED, UNZOOMING, NONE}
var moveState:MOVEMENT_STATE = MOVEMENT_STATE.NONE:
	set(newState):
		if moveState != newState:
			var oldState := moveState
			moveState = newState
			SIGNALS.player_on_movestate_transition.emit(oldState, newState)
var targetStanceState:STANCE_STATE = STANCE_STATE.NONE
var stanceState:STANCE_STATE = STANCE_STATE.NONE:
	set(newState):
		if stanceState != newState:
			var oldState := stanceState
			stanceState = newState
			SIGNALS.player_on_stancestate_transition.emit(oldState, newState)
var jumpState:JUMP_STATE = JUMP_STATE.NONE:
	set(newState):
		if jumpState != newState:
			var oldState := jumpState
			jumpState = newState
			SIGNALS.player_on_jumpstate_transition.emit(oldState, newState)
var zoomState:ZOOM_STATE = ZOOM_STATE.NONE:
	set(newState):
		if zoomState != newState:
			var oldState := zoomState
			zoomState = newState
			SIGNALS.player_on_zoomstate_transition.emit(oldState, newState)

var jumpLockout:float = 0
var camCrouchProgressCoef:float = 0
var camLowCrouchProgressCoef:float = 0
var zoomFactor:float = 1.0
var zoomStep:int = 0
var hoverImpulse:float = 0.0
var clamberLockout:float = 0
var just_entered_water:bool = false

#########################################################################################################################################
### ENGINE CALLBACKS ###
#########################################################################################################################################

func _ready() -> void:
	# set gravity
	PhysicsServer3D.area_set_param(get_viewport().find_world_3d().space, PhysicsServer3D.AREA_PARAM_GRAVITY, physBaseGravity)
	# connect script callbacks
	_signal_connector()
	# build out the player
	_player_assembly()
	return

func _unhandled_input(event:InputEvent) -> void:
	_mouse_handler(event)
	return

func _physics_process(delta:float) -> void:
	# cam effects
	_cameffects_handler(delta)
	
	# movement
	_update_rays()
	_state_manager(delta)
	match moveState:
		MOVEMENT_STATE.GROUNDED:
			_grounded_movement_handler(delta)
		MOVEMENT_STATE.AERIAL:
			_aerial_movement_handler(delta)
		MOVEMENT_STATE.SWIMMING:
			_swimming_movement_handler(delta)
		MOVEMENT_STATE.NOCLIP:
			_noclip_movement_handler(delta)
	return

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	_speed_limiter(state)
	return

#########################################################################################################################################
### SCRIPT CALLBACKS ###
#########################################################################################################################################

func _signal_connector() -> void:
	SIGNALS.player_on_movestate_transition.connect(_on_movestate_transition)
	SIGNALS.player_on_jumpstate_transition.connect(_on_jumpstate_transition)
	SIGNALS.player_on_stancestate_transition.connect(_on_stancestate_transition)
	return

#########################################################################################################################################
### ASSEMBLY ###
#########################################################################################################################################

func _player_assembly() -> void:
	self.mass = playerMass
	%headEyes.fov = SETTINGS.player_fov
	
	# position the player's head and eyes.
	%headNeck.position.x = playerHeadOffsetX
	%headNeck.position.y = playerHeight * playerHeadEyesHeightCoef
	%headNeck.position.z = 0
	
	%headEyes.position.x = 0
	%headEyes.position.y = playerHeadOffsetY
	%headEyes.position.z = playerHeadOffsetZ
	
	# create and position the player's numerous collision hulls
	var apothem:float = (playerWidth / 2) * cos(PI / playerSides)
	var tip_height:float = tan(deg_to_rad(playerTipAngle)) * apothem
	var standHullHeight = playerHeight - (playerHeight * playerStepHeightCoef) + tip_height
	var crouchHullHeight = (playerHeight * playerCrouchHeightCoef) - (playerHeight * playerStepHeightCoef) + tip_height
	var lowcrouchHullHeight = (playerHeight * playerLowCrouchHeightCoef) - (playerHeight * playerStepHeightCoef) + tip_height
	var justTheTipsHeight =  (tip_height * 2)
	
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
	
	%crouchHull.disabled = true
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
	
	%lowcrouchHull.disabled = true
	%lowcrouchHull.shape = mathUtils.create_custom_gem_shape(
		lowcrouchHullHeight,
		playerWidth / 2,
		playerSides,
		playerTipAngle
	)
	%lowcrouchHull.position.x = 0
	%lowcrouchHull.position.y = (playerHeight * playerStepHeightCoef) + (lowcrouchHullHeight / 2) - tip_height
	%lowcrouchHull.position.z = 0
	%lowcrouchHull.shape.margin = 0
	
	%uncrouchShape.enabled = false
	%uncrouchShape.add_exception(self)
	%uncrouchShape.shape = mathUtils.create_custom_gem_shape(
		justTheTipsHeight,
		playerWidth / 2,
		playerSides,
		playerTipAngle
	)
	%uncrouchShape.position.x = 0
	%uncrouchShape.position.y = (playerHeight * playerStepHeightCoef) + crouchHullHeight - (tip_height * 2)
	%uncrouchShape.position.z = 0
	%uncrouchShape.target_position.x = 0
	%uncrouchShape.target_position.y = standHullHeight - crouchHullHeight
	%uncrouchShape.target_position.z = 0
	
	%unlowcrouchShape.enabled = false
	%unlowcrouchShape.add_exception(self)
	%unlowcrouchShape.shape = mathUtils.create_custom_gem_shape(
		justTheTipsHeight,
		playerWidth / 2,
		playerSides,
		playerTipAngle
	)
	%unlowcrouchShape.position.x = 0
	%unlowcrouchShape.position.y = (playerHeight * playerStepHeightCoef) + lowcrouchHullHeight - (tip_height * 2)
	%unlowcrouchShape.position.z = 0
	%unlowcrouchShape.target_position.x = 0
	%unlowcrouchShape.target_position.y = crouchHullHeight - lowcrouchHullHeight
	%unlowcrouchShape.target_position.z = 0
	
	_create_ray_ring(
		"legRay",
		%standHull,
		(playerHeight * playerStepHeightCoef)*2,
		standHullHeight,
		playerWidth / 2,
		playerSides,
		playerTipAngle,
		physStepRadiusTrim
	)
	
	# interaction nodes
	%interactRay.enabled = true
	%interactRay.add_exception(self)
	%interactRay.target_position.x = 0
	%interactRay.target_position.y = -interactReach
	%interactRay.target_position.z = 0
	
	%interactShape.enabled = true
	%interactShape.add_exception(self)
	%interactShape.shape.radius = playerHeight * interactAssistCoef
	%interactShape.shape.height = 0.1
	%interactShape.target_position.x = 0
	%interactShape.target_position.y = -interactReach + 0.05
	%interactShape.target_position.z = 0
	
	# water detection
	%waterRay.enabled = true
	%waterRay.add_exception(self)
	%waterRay.position.x = 0
	%waterRay.position.y = (playerHeight * playerHeadEyesHeightCoef) + playerHeadOffsetY
	%waterRay.position.z = 0
	%waterRay.target_position.x = 0
	%waterRay.target_position.y = -standHullHeight + (playerHeight - ((playerHeight * playerHeadEyesHeightCoef) + playerHeadOffsetY))
	%waterRay.target_position.z = 0
	
	%waterProbe.position.x = 0
	%waterProbe.position.y = (playerHeight * playerSwimHeightCoef) - (playerHeight * playerHeadEyesHeightCoef)
	%waterProbe.position.z = 0
	return

### HELPER FUNCTIONS ###

func _create_ray_ring(
	prefix:String, 	# the naming convention of the downward-facing raycasts
	parent:Node3D, 	# the parent shape of the downward-facing raycasts
	length:float, 	# the length of the downward-facing raycasts
	height:float, 	# the height of the gem-shape
	radius:float, 	# the radius of the gem-shape
	sides:int, 		# the number of sides of the gem-shape
	sharpness:float, 	# the sharpness of the gem-shape
	radius_trim:float = 0.0 # adjusts the ray ring's radius without changing its height
) -> void:	
	var ray_dict:Dictionary = get("%ss" % prefix)
	
	var apothem:float = radius * cos(PI / sides)
	var tip_height:float = tan(deg_to_rad(sharpness)) * apothem
	var ring_height:float = (height / 2) - tip_height
	var ring_radius:float = radius + radius_trim
	
	# first, we create the center ray, which is always IDs#0
	var centerRay := RayCast3D.new()
	centerRay.enabled = true
	centerRay.hit_from_inside = false
	centerRay.process_mode = Node.PROCESS_MODE_ALWAYS
	centerRay.name = "%s%s" % [prefix, 0]
	centerRay.position = Vector3(0, -ring_height, 0)
	centerRay.target_position = Vector3(0, -length, 0)
	parent.add_child(centerRay)
	ray_dict["IDs"].append(centerRay)
	
	# now we create the ring
	for i in sides:
		var angle:float = TAU * i / sides
		var x:float = cos(angle) * ring_radius
		var z:float = sin(angle) * ring_radius
		
		var ray := RayCast3D.new()
		ray.enabled = true
		ray.hit_from_inside = false
		ray.process_mode = Node.PROCESS_MODE_ALWAYS
		ray.name = "%s%s" % [prefix, i+1]
		ray.position = Vector3(x, -ring_height, z)
		ray.target_position = Vector3(0, -length, 0)
		
		parent.add_child(ray)
		ray_dict["IDs"].append(ray)
	return

#########################################################################################################################################
### MOUSELOOK ###
#########################################################################################################################################

func _mouse_handler(event:InputEvent) -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			%headPivot.rotation_degrees.y += (-event.relative.x * SETTINGS.sensitivity)/45.457 # arbitrary number to force mouse sens figures to match source 1's
			%headPivot.rotation_degrees.x += (-event.relative.y * SETTINGS.sensitivity)/45.457 # arbitrary number to force mouse sens figures to match source 1's
			%headPivot.rotation_degrees.x = clamp(%headPivot.rotation_degrees.x,-90,90)
			
		if Input.is_action_just_pressed("Pause"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseButton and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	return

#########################################################################################################################################
### CAMEFFECTS ###
#########################################################################################################################################

func _cameffects_handler(delta:float) -> void:
	_debug_tpp_transitioner(delta)
	_stance_cam_transitioner(delta)
	_zoom_cam_transitioner(delta)
	_view_roll(delta)
	return

func _debug_tpp_transitioner(delta:float) -> void:
	var playerTPPOffset:Vector3 = Vector3(playerTPPOffsetX,playerTPPOffsetY,playerTPPOffsetZ)
	if ACTIONS.thirdperson:
		%headEyes.position = mathUtils.lerp_toward(%headEyes.position,playerTPPOffset,playerTPPTransitionSpeed*delta,playerTPPOffset*0.9)
	else:
		%headEyes.position = mathUtils.lerp_toward(%headEyes.position,Vector3.ZERO,playerTPPTransitionSpeed*delta,playerTPPOffset*0.1)
	return

func _stance_cam_transitioner(delta:float) -> void:
	var camStandingHeight = playerHeight * playerHeadEyesHeightCoef
	var camCrouchAdjust = playerHeight - (playerHeight * playerCrouchHeightCoef)
	var camLowCrouchAdjust = playerHeight - (playerHeight * playerLowCrouchHeightCoef)
	var camCrouchingHeight = camStandingHeight - camCrouchAdjust
	var camLowCrouchingHeight = camStandingHeight - camLowCrouchAdjust
	
	if targetStanceState in [STANCE_STATE.CROUCHED]:
		%headNeck.position.y = mathUtils.lerp_toward(%headNeck.position.y,camCrouchingHeight,playerCrouchSpeed*delta,camCrouchingHeight+(camCrouchAdjust*0.10))
	elif targetStanceState in [STANCE_STATE.LOWCROUCHED]:
		%headNeck.position.y = mathUtils.lerp_toward(%headNeck.position.y,camLowCrouchingHeight,playerCrouchSpeed*delta,camLowCrouchingHeight+(camLowCrouchAdjust*0.10))
	else:
		%headNeck.position.y = mathUtils.lerp_toward(%headNeck.position.y,camStandingHeight,playerCrouchSpeed*delta,camStandingHeight-(camCrouchAdjust*0.10))
	camCrouchProgressCoef = clamp(snapped(inverse_lerp(camStandingHeight,camCrouchingHeight,%headNeck.position.y),0.01),0.0,1.0)
	camLowCrouchProgressCoef = clamp(snapped(inverse_lerp(camCrouchingHeight,camLowCrouchingHeight,%headNeck.position.y),0.01),0.0,1.0)
	return

func _zoom_cam_transitioner(delta:float) -> void:
	var noZoom:float = SETTINGS.player_fov
	var minZoom:float = noZoom / zoomMin
	var maxZoom:float = noZoom / zoomMax
	var zoom_step:float = (minZoom - maxZoom) / (zoomSteps + 1)
	if ACTIONS.secondaryfire and _can_zoom():
		zoomState = ZOOM_STATE.ZOOMED
		if ACTIONS.zoomin:
			if zoomStep <= (zoomSteps):
				zoomStep += 1
			elif SETTINGS.cycle_zoom and zoomStep > zoomSteps:
				zoomStep = 0
		elif ACTIONS.zoomout and zoomStep > 0:
			zoomStep -= 1
		var target = minZoom - (zoom_step * zoomStep)
		%headEyes.fov = lerp(%headEyes.fov,target,zoomSpeed*delta)
	else:
		zoomStep = 0
		if %headEyes.fov != noZoom:
			%headEyes.fov = mathUtils.lerp_toward(%headEyes.fov,noZoom,zoomSpeed*delta,noZoom - (noZoom - minZoom) * 0.1)
			zoomState = ZOOM_STATE.UNZOOMING
		else:
			zoomState = ZOOM_STATE.NONE
	zoomFactor = snapped(noZoom / %headEyes.fov,0.1)
	return

func _view_roll(delta:float) -> void:
	return

### HELPER FUNCTIONS ###

func _can_zoom() -> bool:
	return true

#########################################################################################################################################
### MOVEMENT ###
#########################################################################################################################################

# each of the functions in these handlers represents a different movement archetype, which can be freely plucked out / re-added as desired.
# order DOES somewhat matter, though, so if you pull something out, make sure to put it back in the same place.
func _grounded_movement_handler(delta:float) -> void:
	_grounded_slope_repel()
	_grounded_locomotion(delta)
	_grounded_jump()
	return

func _aerial_movement_handler(delta:float) -> void:
	_aerial_locomotion(delta)
	return

func _swimming_movement_handler(delta:float) -> void:
	_swimming_locomotion(delta)
	_swimming_surface_cling(delta)
	_swimming_ledge_clamber(delta)
	return

func _treading_movement_handler(delta:float) -> void:
	return

func _noclip_movement_handler(delta:float) -> void:
	_noclip_locomotion(delta)
	return

func _on_movestate_transition(oldState:MOVEMENT_STATE, newState:MOVEMENT_STATE) -> void:
	# noclip resetters
	if newState == MOVEMENT_STATE.NOCLIP:
		stanceState = STANCE_STATE.NONE
		%standHull.disabled = true
		%crouchHull.disabled = true
		%lowcrouchHull.disabled = true
		%uncrouchShape.enabled = false
		%unlowcrouchShape.enabled = false
		for legRay in legRays["IDs"]:
			legRay.enabled = false
		%waterRay.enabled = false
	if oldState == MOVEMENT_STATE.NOCLIP:
		stanceState = STANCE_STATE.NONE
		%standHull.disabled = false
		for legRay in legRays["IDs"]:
			legRay.enabled = true
		%waterRay.enabled = true
	
	# jumping
	if oldState == MOVEMENT_STATE.AERIAL and newState == MOVEMENT_STATE.GROUNDED:
		jumpState = JUMP_STATE.LANDING
	
	#swimming
	if newState == MOVEMENT_STATE.SWIMMING:
		just_entered_water = true
	return

func _on_jumpstate_transition(oldState:JUMP_STATE, newState:JUMP_STATE) -> void:
	if moveState == MOVEMENT_STATE.NOCLIP:
		return
	if newState == JUMP_STATE.JUMPING:
		jumpLockout = physJumpCooldownTime
	if newState == JUMP_STATE.LANDING:
		jumpLockout = physJumpRecoverTime
	return

func _on_stancestate_transition(oldState:STANCE_STATE, newState:STANCE_STATE) -> void:
	if newState in [STANCE_STATE.NONE]:
		%standHull.disabled = false
		%crouchHull.disabled = true
		%lowcrouchHull.disabled = true
		%uncrouchShape.enabled = false
		%unlowcrouchShape.enabled = false
	if newState in [STANCE_STATE.CROUCHED]:
		%standHull.disabled = true
		%crouchHull.disabled = false
		%lowcrouchHull.disabled = true
		%uncrouchShape.enabled = true
		%unlowcrouchShape.enabled = false
	if newState in [STANCE_STATE.LOWCROUCHED]:
		%standHull.disabled = true
		%crouchHull.disabled = true
		%lowcrouchHull.disabled = false
		%uncrouchShape.enabled = true
		%unlowcrouchShape.enabled = true
	return

func _state_manager(delta:float) -> void:
	# movement states
	if ACTIONS.noclip:
		moveState = MOVEMENT_STATE.NOCLIP
	elif _is_in_water():
		moveState = MOVEMENT_STATE.SWIMMING
	elif _is_on_floor():
		moveState = MOVEMENT_STATE.GROUNDED
	else:
		moveState = MOVEMENT_STATE.AERIAL
	
	# jumping
	if jumpLockout > 0:
		jumpLockout = max(jumpLockout - delta,0.0)
	if not jumpLockout:
		jumpState = JUMP_STATE.NONE
	
	# swim ledge clambering
	if clamberLockout > 0:
		clamberLockout = max(clamberLockout - delta,0)
	
	# crouching, low-crouching
	if not moveState in [MOVEMENT_STATE.NOCLIP]:
		
		# target state handler
		if stanceState in [STANCE_STATE.NONE]: # IF CURRENTLY STANDING...
			if not ACTIONS.crouch and not ACTIONS.walk: # ...AND PRESSING NOTHING
				targetStanceState = STANCE_STATE.NONE
			if ACTIONS.crouch and not ACTIONS.walk: # ...AND PRESSING CROUCH
				targetStanceState = STANCE_STATE.CROUCHED
			if not ACTIONS.crouch and ACTIONS.walk: # ...AND PRESSING WALK
				targetStanceState = STANCE_STATE.NONE
			if ACTIONS.crouch and ACTIONS.walk: # ...AND PRESSING BOTH
				targetStanceState = STANCE_STATE.LOWCROUCHED
		if stanceState in [STANCE_STATE.CROUCHED]: # IF CURRENTLY CROUCHING...
			if not ACTIONS.crouch and not ACTIONS.walk: # ...AND PRESSING NOTHING
				if _can_stand():
					targetStanceState = STANCE_STATE.NONE
				else:
					targetStanceState = STANCE_STATE.CROUCHED
			if ACTIONS.crouch and not ACTIONS.walk: # ...AND PRESSING CROUCH
				targetStanceState = STANCE_STATE.CROUCHED
			if not ACTIONS.crouch and ACTIONS.walk: # ...AND PRESSING WALK
				if _can_stand():
					targetStanceState = STANCE_STATE.NONE
				else:
					targetStanceState = STANCE_STATE.LOWCROUCHED
			if ACTIONS.crouch and ACTIONS.walk: # ...AND PRESSING BOTH
				targetStanceState = STANCE_STATE.LOWCROUCHED
		if stanceState in [STANCE_STATE.LOWCROUCHED]: # IF CURRENTLY LOWCROUCHING...
			if not ACTIONS.crouch and not ACTIONS.walk: # ...AND PRESSING NOTHING
				if _can_crouch():
					if _can_stand():
						targetStanceState = STANCE_STATE.NONE
					else:
						targetStanceState = STANCE_STATE.CROUCHED
			if ACTIONS.crouch and not ACTIONS.walk: # ...AND PRESSING CROUCH
				if _can_crouch():
					targetStanceState = STANCE_STATE.CROUCHED
			if not ACTIONS.crouch and ACTIONS.walk: # ...AND PRESSING WALK
				if _can_stand():
					targetStanceState = STANCE_STATE.NONE
				else:
					targetStanceState = STANCE_STATE.LOWCROUCHED
			if ACTIONS.crouch and ACTIONS.walk: # ...AND PRESSING BOTH
				targetStanceState = STANCE_STATE.LOWCROUCHED
		
		# stance state handler
		if targetStanceState in [STANCE_STATE.NONE]: # IF TRYING TO STAND...
			if stanceState in [STANCE_STATE.NONE]: # ...AND CURRENTLY STANDING
				stanceState = STANCE_STATE.NONE
			if stanceState in [STANCE_STATE.CROUCHED]: # ...AND CURRENTLY CROUCHING
				if _can_stand():
					stanceState = STANCE_STATE.NONE
			if stanceState in [STANCE_STATE.LOWCROUCHED]: # ...AND CURRENTLY LOWCROUCHING
				if _can_crouch():
					if _can_stand():
						stanceState = STANCE_STATE.NONE
					else:
						stanceState = STANCE_STATE.CROUCHED
		if targetStanceState in [STANCE_STATE.CROUCHED]: # IF TRYING TO CROUCH...
			if stanceState in [STANCE_STATE.NONE]: # ...AND CURRENTLY STANDING
				if camCrouchProgressCoef == 1:
					stanceState = STANCE_STATE.CROUCHED
			if stanceState in [STANCE_STATE.CROUCHED]: # ...AND CURRENTLY CROUCHING
				stanceState = STANCE_STATE.CROUCHED
			if stanceState in [STANCE_STATE.LOWCROUCHED]: # ...AND CURRENTLY LOWCROUCHING
				if _can_crouch():
					stanceState = STANCE_STATE.CROUCHED
		if targetStanceState in [STANCE_STATE.LOWCROUCHED]: # IF TRYING TO LOWCROUCH...
			if stanceState in [STANCE_STATE.NONE]: # ...AND CURRENTLY STANDING
				if camCrouchProgressCoef == 1:
					if camLowCrouchProgressCoef == 1:
						stanceState = STANCE_STATE.LOWCROUCHED
					else:
						stanceState = STANCE_STATE.CROUCHED
			if stanceState in [STANCE_STATE.CROUCHED]: # ...AND CURRENTLY CROUCHING
				if camLowCrouchProgressCoef == 1:
					stanceState = STANCE_STATE.LOWCROUCHED
			if stanceState in [STANCE_STATE.LOWCROUCHED]: # ...AND CURRENTLY LOWCROUCHING
				stanceState = STANCE_STATE.LOWCROUCHED
	else:
		stanceState = STANCE_STATE.NONE
		targetStanceState = STANCE_STATE.NONE
	return

func _speed_limiter(state: PhysicsDirectBodyState3D) -> void:
	if state.linear_velocity.length() > physMaxSpeed:
		state.linear_velocity = state.linear_velocity.limit_length(physMaxSpeed)
	return

#### GROUNDED ###########################################################################################################################

func _grounded_locomotion(delta:float) -> void:
	## general non-specialized grounded locomotion (with integrated hover suspension)
	
	# first, we determine the raw horizontal direction the player is attempting to move
	var inputDir = Vector3(-ACTIONS.axisLFTRGT,0,-ACTIONS.axisFWDBCK).normalized()
	var targetDir:Vector3
	targetDir.x = (inputDir.z * -%headPivot.global_basis.x.z) + (inputDir.x * %headPivot.global_basis.x.x)
	targetDir.y = 0
	targetDir.z = (inputDir.z * %headPivot.global_basis.x.x) + (inputDir.x * %headPivot.global_basis.x.z)
	
	# then, we align that horizontal vector along the slope of the ground beneath the player, so they will naturally rise when climbing slopes and fall when descending.
	if legRays["virtual normal"].y > 0.0:
		targetDir.y = -targetDir.dot(legRays["virtual normal"]) / legRays["virtual normal"].y
		targetDir = targetDir.normalized()
	
	# next, we determine the speed the player wants to move at
	var targetMoveSpeedCoef:float
	if targetStanceState in [STANCE_STATE.NONE]:
		if ACTIONS.sprint:
			targetMoveSpeedCoef = physSprintSpeedCoef
		elif ACTIONS.walk:
			targetMoveSpeedCoef = physWalkSpeedCoef
		else:
			targetMoveSpeedCoef = 1.0
	if targetStanceState in [STANCE_STATE.CROUCHED]:
		targetMoveSpeedCoef = physCrouchSpeedCoef
	if targetStanceState in [STANCE_STATE.LOWCROUCHED]:
		targetMoveSpeedCoef = physLowCrouchSpeedCoef
	
	# now, we need to account for slopes, which (usually) slow the player down when ascending, and speed them up while descending
	var slopeSpeedCoef:float = 1.0
	var slopeAng:float = rad_to_deg(legRays["virtual normal"].angle_to(Vector3(0,1,0))) # get the angle of the slope in degrees
	var slopeAngCoef:float = clamp(slopeAng / physMaxFloorAng, 0, 1) # create a coefficient comparing the slope angle against the player's physMaxFloorAng
	if targetDir != Vector3(0,0,0) and slopeAngCoef > 0: # don't touch the player's slope coef if they're not moving on a slope.
		var downhillDir:Vector3 = Vector3(0,-1,0).slide(legRays["virtual normal"]) # ]
		downhillDir.y = 0                                                          # ]--- establish, horizontally, which direction is considered downhill
		downhillDir = downhillDir.normalized()                                     # ]
		var relativeDir:float = targetDir.dot(downhillDir) # compare the player's target direction against the direction of the slope.
		if relativeDir > 0: # if traveling downhill
			slopeSpeedCoef = lerp(1.0, physSlopeSpeedupCoef, relativeDir * slopeAngCoef)
		elif relativeDir < 0: # if traveling uphill
			slopeSpeedCoef = lerp(1.0, physSlopeSlowdownCoef, abs(relativeDir) * slopeAngCoef)
	
	# next, water, which slows the player down as it rises higher
	var waterSlowdownCoef = _get_water_slowdown_coef()
	
	# combine all the speed modifiers together to get a final target speed the player wants to move at
	var targetSpd:float = targetMoveSpeedCoef * slopeSpeedCoef * waterSlowdownCoef * physBaseGroundSpeed
	
	# next, we handle acceleration (locomotion) and deceleration (friction)
	var currentVelocity:Vector3 = self.linear_velocity - legRays["surface velocity"]
	var currentSpd:float = currentVelocity.length()
	var targetVelocity:Vector3 = currentVelocity
	var groundfrictionCoef = _get_ground_friction_coef(legRays["contacts"])
	
	# friction
	if currentSpd > 0 and physBaseGroundDecelCoef > 0: # only apply friction if the player is moving and friction is set
		var decelDelta:float = max(currentSpd, physGroundMinDecelSpeed) * physBaseGroundDecelCoef * groundfrictionCoef * delta # determine how much the player's speed could change from deceleration this frame.
		var newSpd:float = max(currentSpd - decelDelta, 0.0) # calculate the player's new speed after applying the delta to their current speed.
		var newSpdCoef:float = newSpd/currentSpd # convert the new speed to a coefficient to skip needing to figure out the player's current heading.
		targetVelocity = targetVelocity * newSpdCoef # apply the new speed to the player's target velocity
	
	# locomotion
	if targetDir != Vector3(0,0,0) and physBaseGroundAccelCoef > 0: # only apply acceleration if the player is trying to move and can move.
		var relativeSpd:float = targetVelocity.dot(targetDir) # determine the player's current speed in relation to their desired heading
		var requiredSpd:float = targetSpd - relativeSpd # determine how much speed would be required to reach the target speed this frame
		if requiredSpd > 0: # only try to apply an accelerative force to the player if they're not already moving at or faster than their target speed.
			var baseAccelDelta:float = physBaseGroundSpeed * physBaseGroundAccelCoef * groundfrictionCoef * min(targetMoveSpeedCoef,1.0) * delta # determine how much the player's speed could change from acceleration this frame
			var accelDelta:float = min(baseAccelDelta, requiredSpd) # cap the delta if it would cause the player to exceed their target speed
			targetVelocity = targetVelocity + (targetDir * accelDelta) # apply the new speed to the player's target velocity
	
	# lastly, we handle the player's hover/stair-handling
	var speedLimit:float = max(targetSpd,targetVelocity.length())
	var hoverAccel:float = physStepHeightPID.update(physStepTargetHeightCoef+(get_gravity().length() / physStepHeightPID.proportional),legRays["shortest ray"],delta)
	targetVelocity.y += (hoverAccel - get_gravity().length()) * delta # remove gravity here so gravity's acceleration doesn't eat into the player's maximum speed.
	targetVelocity = targetVelocity.limit_length(speedLimit) # integrate hover acceleration into the final target vector such that it doesn't add additional speed if the player is already travelling at their maximum velocity
	
	# finally, we apply everything we calculated onto the player.
	var force:Vector3 = ((targetVelocity + legRays["surface velocity"]) - self.linear_velocity) / delta # determine how much force is required to reach the target velocity from the player's current velocity this frame.
	force.y += get_gravity().length() # re-add gravity from when we removed it in the earlier hover calculations
	self.apply_force(force * self.mass) # apply the force, accounting for the mass of the player's body.
	
	#... also we apply an equal and opposite force to the props under the player's legRays.
	_newtons_third_law(force * self.mass, legRays["contacts"], false)
	return

func _grounded_jump() -> void:
	if ACTIONS.jump and jumpState == JUMP_STATE.NONE:
		jumpState = JUMP_STATE.JUMPING
		var desiredNormal:Vector3
		desiredNormal = (legRays["virtual normal"] + Vector3(0,1,0)).normalized()
		var targetVelocity:Vector3
		targetVelocity.x = self.linear_velocity.x + (desiredNormal.x * physBaseJumpImpulse)
		targetVelocity.y = max(self.linear_velocity.y,0) + (desiredNormal.y * physBaseJumpImpulse) 
		targetVelocity.z = self.linear_velocity.z + (desiredNormal.z * physBaseJumpImpulse)
		var force:Vector3
		force = targetVelocity - self.linear_velocity
		force.y -= hoverImpulse
		
		self.apply_impulse(force * self.mass)
		_newtons_third_law(force * self.mass, legRays["contacts"], true)
	return

func _grounded_slope_repel() -> void:
	## repels the player away from steep surfaces that their legRays are intersecting (otherwise you can stand mostly over top of steep uphill slope transitions, which looks weird)
	var force:Vector3 = Vector3(0,0,0)
	for legRay:RayCast3D in legRays["IDs"]:
		if legRay.is_colliding():
			var normal:Vector3 = legRay.get_collision_normal()
			var slopeAngle:float = rad_to_deg(normal.angle_to(Vector3(0,1,0)))
			if slopeAngle > physMaxFloorAng and normal.y > 0: # only repel non-traversible floor surfaces
				var repelDir:Vector3 = Vector3(normal.x, 0, normal.z).normalized() # only repel the player away horizontally
				var contactToPlayer:Vector3 = self.global_position - legRay.get_collision_point()
				contactToPlayer.y = 0
				contactToPlayer = contactToPlayer.normalized()
				var alignment:float = max(repelDir.dot(contactToPlayer), 0) # only repel uphill surfaces (otherwise the player will get yeeted off of ledges preceding big cliffs)
				var steepness:float = clamp((slopeAngle - physMaxFloorAng) / (90.0 - physMaxFloorAng),0.0,1.0)
				var steepnessCoef:float = lerp(0.5,1.0,steepness) # stronger repel force for steeper surfaces
				force += repelDir * alignment * steepnessCoef * (physSlopeRepelForce/legRays["IDs"].size()) # each ray touching a valid surface adds its' own force
	self.apply_force(force * self.mass)
	_newtons_third_law(force * self.mass, legRays["contacts"], false)
	return

#### AERIAL #############################################################################################################################

func _aerial_locomotion(delta:float) -> void:
	## general non-specialized aerial locomotion ("air-strafing")
	
	# first, we determine the direction the player is attempting to move
	var inputDir = Vector3(-ACTIONS.axisLFTRGT,0,-ACTIONS.axisFWDBCK).normalized()
	var targetDir:Vector3
	targetDir.x = (inputDir.z * -%headPivot.global_basis.x.z) + (inputDir.x * %headPivot.global_basis.x.x)
	targetDir.y = 0
	targetDir.z = (inputDir.z * %headPivot.global_basis.x.x) + (inputDir.x * %headPivot.global_basis.x.z)
	
	# next, we determine the speed the player wants to move at (ignoring sprint, since the player cannot sprint in the air)
	var targetMoveSpeedCoef:float
	if targetStanceState in [STANCE_STATE.NONE]:
		if ACTIONS.walk:
			targetMoveSpeedCoef = physWalkSpeedCoef
		else:
			targetMoveSpeedCoef = 1.0
	if targetStanceState in [STANCE_STATE.CROUCHED]:
		targetMoveSpeedCoef = physCrouchSpeedCoef
	if targetStanceState in [STANCE_STATE.LOWCROUCHED]:
		targetMoveSpeedCoef = physLowCrouchSpeedCoef
	
	# calculate the final target speed
	var targetSpd:float = targetMoveSpeedCoef * physBaseAirSpeed
	
	# next, we handle acceleration (locomotion) and deceleration (friction)
	var currentVelocity:Vector3 = Vector3(self.linear_velocity.x, 0, self.linear_velocity.z)
	var currentSpd:float = currentVelocity.length()
	var targetVelocity:Vector3 = currentVelocity
	
	# friction
	if currentSpd > 0 and physBaseAirDecelCoef > 0: # only apply friction if the player is moving and friction is set
		var decelDelta:float = currentSpd * physBaseAirDecelCoef * delta # determine how much the player's speed could change from deceleration this frame.
		var newSpd:float = max(currentSpd - decelDelta, 0.0) # calculate the player's new speed after applying the delta to their current speed.
		var newSpdCoef:float = newSpd/currentSpd # convert the new speed to a coefficient to skip needing to figure out the player's current heading.
		targetVelocity = targetVelocity * newSpdCoef # apply the new speed to the player's target velocity
	
	# locomotion
	if targetDir != Vector3(0,0,0) and physBaseAirAccelCoef > 0: # only apply acceleration if the player is trying to move and can move.
		var relativeSpd:float = targetVelocity.dot(targetDir) # determine the player's current speed in relation to their desired heading
		var requiredSpd:float = targetSpd - relativeSpd # determine how much speed would be required to reach the target speed this frame
		if requiredSpd > 0: # only accelerate if speed along the desired heading is below the target speed.
			var baseAccelDelta:float = physBaseGroundSpeed * physBaseAirAccelCoef * min(targetMoveSpeedCoef,1.0) * delta # determine how much the player's speed could change from acceleration this frame
			var accelDelta:float = min(baseAccelDelta, requiredSpd) # cap the delta if it would cause the player to exceed their target speed
			targetVelocity = targetVelocity + (targetDir * accelDelta) # apply the new speed to the player's target velocity
	
	# finally, we apply everything we calculated onto the player.
	var force:Vector3 = (targetVelocity - currentVelocity) / delta # determine how much force is required to reach the target velocity from the player's current velocity this frame.
	self.apply_force(force * self.mass) # apply the force, accounting for the mass of the player's body.
	return

#### SWIMMING ###########################################################################################################################

func _swimming_locomotion(delta:float) -> void:
	## general non-specialized waterborne locomotion
	
	# first, we determine the direction the player is attempting to move
	var inputDir = Vector3(ACTIONS.axisLFTRGT,ACTIONS.axisUPDOWN,ACTIONS.axisFWDBCK).normalized()
	var targetDir:Vector3
	targetDir.x = (inputDir.z * -%headPivot.global_basis.z.x) + (inputDir.x * -%headPivot.global_basis.x.x)
	targetDir.y = (inputDir.z * -%headPivot.global_basis.z.y) + (inputDir.x * -%headPivot.global_basis.x.y) + inputDir.y
	targetDir.z = (inputDir.z * -%headPivot.global_basis.z.z) + (inputDir.x * -%headPivot.global_basis.x.z)
	targetDir = targetDir.limit_length(1.0)
	
	# next, we determine the speed the player wants to move at (crouch controls descent while swimming)
	var targetMoveSpeedCoef:float
	if ACTIONS.sprint:
		targetMoveSpeedCoef = physSprintSpeedCoef
	elif ACTIONS.walk:
		targetMoveSpeedCoef = physWalkSpeedCoef
	else:
		targetMoveSpeedCoef = 1.0
	
	# calculate the final target speed
	var targetSpd:float = targetMoveSpeedCoef * physBaseSwimSpeed
	
	# next, we handle acceleration (locomotion) and deceleration (friction)
	var currentVelocity:Vector3 = self.linear_velocity
	var currentSpd:float = currentVelocity.length()
	var targetVelocity:Vector3 = currentVelocity
	
	# friction
	if currentSpd > 0 and physBaseSwimDecelCoef > 0: # only apply friction if the player is moving and friction is set
		var decelDelta:float = currentSpd * physBaseSwimDecelCoef * delta # determine how much the player's speed could change from deceleration this frame.
		var newSpd:float = max(currentSpd - decelDelta, 0.0) # calculate the player's new speed after applying the delta to their current speed.
		var newSpdCoef:float = newSpd/currentSpd # convert the new speed to a coefficient to skip needing to figure out the player's current heading.
		targetVelocity = targetVelocity * newSpdCoef # apply the new speed to the player's target velocity
	
	# locomotion
	if targetDir != Vector3(0,0,0) and physBaseSwimAccelCoef > 0: # only apply acceleration if the player is trying to move and can move.
		var relativeSpd:float = targetVelocity.dot(targetDir) # determine the player's current speed in relation to their desired heading
		var requiredSpd:float = targetSpd - relativeSpd # determine how much speed would be required to reach the target speed this frame
		if requiredSpd > 0: # only accelerate if speed along the desired heading is below the target speed.
			var baseAccelDelta:float = physBaseSwimSpeed * physBaseSwimAccelCoef * min(targetMoveSpeedCoef,1.0) * delta # determine how much the player's speed could change from acceleration this frame
			var accelDelta:float = min(baseAccelDelta, requiredSpd) # cap the delta if it would cause the player to exceed their target speed
			targetVelocity = targetVelocity + (targetDir * accelDelta) # apply the new speed to the player's target velocity
	
	# lastly, we handle the player's hover/stair-handling, which unlike Grounded's, only pushes the player upward.
	var speedLimit:float = max(targetSpd,targetVelocity.length())
	var hoverAccel:float = physStepHeightPID.update(physStepTargetHeightCoef,legRays["shortest ray"],delta)
	if hoverAccel > 0:
		targetVelocity.y += hoverAccel * delta
		targetVelocity = targetVelocity.limit_length(speedLimit)

	# since the player is swimming, we want them to sink if they're not actively moving.
	var stoppedDownforce:float
	if currentSpd < physBaseSwimSpeed * physLowCrouchSpeedCoef:
		stoppedDownforce = 0.7
	else:
		stoppedDownforce = 1.0
	
	# finally, we apply everything we calculated onto the player.
	var force:Vector3 = (targetVelocity - currentVelocity) / delta
	force.y += physBaseGravity * stoppedDownforce
	self.apply_force(force * self.mass) # apply the force, accounting for the mass of the player's body.
	return

func _swimming_surface_cling(delta:float) -> void:
	## the player will attempt to keep their head above water while they are swimming.
	## from a technical perspective, this is when the player's waterProbe is underwater, but the waterRay (and thus the camera) isn't.
	## the force responsible for this can be easily overpowered by simply swimming down, but also by crouching.
	if %waterRay.is_colliding() and stanceState == STANCE_STATE.NONE:
		var midpoint:float = (%waterRay.position.y - (playerHeight * playerSwimHeightCoef)) / %waterRay.target_position.length()
		var clingAccel:float = physSwimClingHeightPID.update(midpoint,mathUtils.rangefinder(%waterRay),delta)
		var force:Vector3
		force.y = clingAccel
		self.apply_force(force * self.mass)
	return

func _swimming_ledge_clamber(delta:float) -> void:
	if (ACTIONS.jump or ACTIONS.up > 0.5) and %waterRay.is_colliding() and just_entered_water and clamberLockout == 0:
		if _is_clamberable_ledge():
			clamberLockout = physSwimClamberCooldown
			var force:Vector3
			force.y = physSwimClamberStrength if not stanceState == STANCE_STATE.CROUCHED else physSwimClamberStrength * playerCrouchHeightCoef
			self.apply_impulse(force * self.mass)
	just_entered_water = false
	return

#### TREADING ###########################################################################################################################



#### NOCLIP #############################################################################################################################

func _noclip_locomotion(delta:float) -> void:
	## general non-specialized noclip locomotion
	
	# first, we determine the direction the player is attempting to move
	var inputDir = Vector3(ACTIONS.axisLFTRGT,ACTIONS.axisUPDOWN,ACTIONS.axisFWDBCK).normalized()
	var targetDir:Vector3
	targetDir.x = (inputDir.z * -%headPivot.global_basis.z.x) + (inputDir.x * -%headPivot.global_basis.x.x)
	targetDir.y = (inputDir.z * -%headPivot.global_basis.z.y) + (inputDir.x * -%headPivot.global_basis.x.y) + inputDir.y
	targetDir.z = (inputDir.z * -%headPivot.global_basis.z.z) + (inputDir.x * -%headPivot.global_basis.x.z)
	targetDir = targetDir.limit_length(1.0)
	
	# next, we determine the speed the player wants to move at (no crouch because that's how you descend in noclip)
	var targetMoveSpeedCoef:float
	if ACTIONS.sprint:
		targetMoveSpeedCoef = physSprintSpeedCoef
	elif ACTIONS.walk:
		targetMoveSpeedCoef = physLowCrouchSpeedCoef
	else:
		targetMoveSpeedCoef = 1.0
	
	# calculate the final target speed
	var targetSpd:float = targetMoveSpeedCoef * physBaseNoclipSpeed
	
	# next, we handle acceleration (locomotion) and deceleration (friction)
	var currentVelocity:Vector3 = self.linear_velocity
	var currentSpd:float = currentVelocity.length()
	var targetVelocity:Vector3 = currentVelocity
	
	# friction
	if currentSpd > 0 and physBaseNoclipDecelCoef > 0: # only apply friction if the player is moving and friction is set
		var decelDelta:float = currentSpd * physBaseNoclipDecelCoef * delta # determine how much the player's speed could change from deceleration this frame.
		var newSpd:float = max(currentSpd - decelDelta, 0.0) # calculate the player's new speed after applying the delta to their current speed.
		var newSpdCoef:float = newSpd/currentSpd # convert the new speed to a coefficient to skip needing to figure out the player's current heading.
		targetVelocity = targetVelocity * newSpdCoef # apply the new speed to the player's target velocity
	
	# locomotion
	if targetDir != Vector3(0,0,0) and physBaseNoclipAccelCoef > 0: # only apply acceleration if the player is trying to move and can move.
		var relativeSpd:float = targetVelocity.dot(targetDir) # determine the player's current speed in relation to their desired heading
		var requiredSpd:float = targetSpd - relativeSpd # determine how much speed would be required to reach the target speed this frame
		if requiredSpd > 0: # only accelerate if speed along the desired heading is below the target speed.
			var baseAccelDelta:float = physBaseNoclipSpeed * physBaseNoclipAccelCoef * min(targetMoveSpeedCoef,1.0) * delta # determine how much the player's speed could change from acceleration this frame
			var accelDelta:float = min(baseAccelDelta, requiredSpd) # cap the delta if it would cause the player to exceed their target speed
			targetVelocity = targetVelocity + (targetDir * accelDelta) # apply the new speed to the player's target velocity
	
	# finally, we apply everything we calculated onto the player.
	var force:Vector3 = ((targetVelocity - currentVelocity) / delta) - get_gravity() # determine how much force is required to reach the target velocity from the player's current velocity this frame.
	self.apply_force(force * self.mass) # apply the force, accounting for the mass of the player's body.
	return

### HELPER FUNCTIONS ####################################################################################################################

func _can_stand() -> bool:
	if %uncrouchShape.is_colliding():
		return false
	return true

func _can_crouch() -> bool:
	if %unlowcrouchShape.is_colliding():
		return false
	return true

func _is_on_floor() -> bool:
	if jumpState == JUMP_STATE.JUMPING:
		return false
	if not legRays["contacts"].is_empty(): # if at least one legRay is touching a valid, walkable surface
		if moveState == MOVEMENT_STATE.AERIAL: # if the player is aerial, and...
			if legRays["shortest ray"] >= (physStepTargetHeightCoef+(get_gravity().length()/physStepHeightPID.proportional)): # ...none of their legRays aren't at their midpoint, or...
				return false
			if linear_velocity.y - legRays["surface velocity"].y >= 0.05: # ...if they aren't moving downwards relative to the surface they're touching (to prevent the player from "schlooping" to the ground when jumping up from a lower surface)
				return false
			return true
		elif moveState == MOVEMENT_STATE.SWIMMING and legRays["shortest ray"] >= physStepTargetHeightCoef: # swimming hover only applies upward acceleration, so anything past 50% needs to be ignored.
			return false
		else:
			return true
	return false

func _is_in_water() -> bool:
	var query := PhysicsPointQueryParameters3D.new() # our waterProbe is a single node3D attached to the player. we query that node using intersect_point() to determine when it's inside a water volume.
	query.position = %waterProbe.global_position
	query.collision_mask = 1 << 1 # Layer 2: Water
	query.collide_with_bodies = true
	query.collide_with_areas = true
	return not get_world_3d().direct_space_state.intersect_point(query, 1).is_empty()

func _update_rays() -> void:
	## update all data concerning the legRays
	var minHeight:float = 1 # the shortest valid legRay
	var avgNormal:Vector3 = Vector3(0,0,0) # the averaged collision normal between all valid legRays
	var contacts:Dictionary = {} # the contact point of each valid legRay in worldspace, and it's corresponding collider
	var surfaceVelocity:Vector3 = Vector3(0,0,0) # the velocity of the surface beneath the player, averaged between all valid legRays
	var validRays:float = 0 # the number of legRays colliding with a valid, walkable surface.
	for legRay in legRays["IDs"]:
		var normal:float = rad_to_deg(legRay.get_collision_normal().angle_to(Vector3(0,1,0)))
		if legRay.is_colliding() and normal <= physMaxFloorAng: # do not consider rays that aren't colliding or aren't valid.
			validRays += 1
			
			var height:float = 0
			height = mathUtils.rangefinder(legRay)
			minHeight = min(height,minHeight)
			
			contacts[legRay.get_collision_point()] = legRay.get_collider()
			surfaceVelocity += _get_surface_velocity(legRay)
			avgNormal += legRay.get_collision_normal()
	avgNormal = avgNormal / validRays if validRays > 0 else Vector3(0,1,0)
	surfaceVelocity = surfaceVelocity / validRays if validRays > 0 else Vector3(0,0,0)
	legRays["shortest ray"] = minHeight
	legRays["average normal"] = avgNormal
	legRays["contacts"] = contacts
	legRays["virtual normal"] = _get_virtual_normal()
	legRays["surface velocity"] = surfaceVelocity
	return

func _get_virtual_normal() -> Vector3:
	## the "virtual normal" is the approximated slope beneath the player calculated using data gathered from the collisions
	## captured by the player's ring of "legRay" raycasts. this is useful because it means uneven or otherwise non-planar surfaces
	## can be still treated as planar. this means things like stairs can now be automatically treated like a ramp, as though you
	## manually placed an invisible ramp there in the map editor.
	
	# first, gather each valid collision point into a new array
	var points:Array[Vector3] = []
	for contact in legRays["contacts"]:
		points.append(to_local(contact))
	if points.size() < 3: # if there aren't enough valid points, return the next best thing instead.
		return legRays["average normal"]
	
	# then, find the center of all the valid collision points
	var avg:Vector3 = Vector3(0,0,0)
	for point:Vector3 in points:
		avg += point
	avg /= points.size()
	
	# next, use least-squares to approximate the plane beneath the player using the collision points and the average we calculated.
	var xx:float = 0
	var xz:float = 0
	var zz:float = 0
	var xy:float = 0
	var zy:float = 0
	for point in points:
		var x:float = point.x - avg.x
		var y:float = point.y - avg.y
		var z:float = point.z - avg.z
		xx += x * x
		xz += x * z
		zz += z * z
		xy += x * y
		zy += z * y
	
	var determinant:float = (xx * zz) - (xz * xz)
	# if the points we ran calculations on are all, somehow, very nearly co-linear with respect to the slope they're on,
	# the normal we've calculated from them will be useless. In these cases, return average normal instead.
	if abs(determinant) < 0.000001:
		return legRays["average normal"]
	
	var a:float = ((xy * zz) - (zy * xz)) / determinant
	var b:float = ((zy * xx) - (xy * xz)) / determinant
	
	# arrange the results into a normal local to the player
	var localNormal:Vector3 = Vector3(-a, 1, -b).normalized()
	
	# convert the normal back to world space
	return (global_basis * localNormal).normalized()

func _get_surface_velocity(legRay:RayCast3D) -> Vector3:
	## the "surface velocity" is the velocity of the legRay's collision point in relation to worldspace.
	## this figure is useful because, for example, a platform rotating along one it's axes technically has a velocity of zero, but any particular
	## (off-axis) point on that platform still has a velocity, which is important when you're trying to have the player inherit that velocity.
	
	if legRay == null or not legRay.is_colliding():
		return Vector3.ZERO
	
	var bodyState:PhysicsDirectBodyState3D = PhysicsServer3D.body_get_direct_state(legRay.get_collider_rid())
	if bodyState == null:
		return Vector3.ZERO
	
	var contactOffset:Vector3 = legRay.get_collision_point() - bodyState.transform.origin
	return bodyState.get_velocity_at_local_position(contactOffset)

func _newtons_third_law(force:Vector3, contacts:Dictionary, is_impulse:bool) -> void:
	## ...produces an equal and opposite reaction
	var contactForce:Vector3 = -force / contacts.size() if not contacts.is_empty() else Vector3(0,0,0)
	for contact:Vector3 in contacts:
		var body = contacts[contact]
		if body is RigidBody3D:
			var contactOffset:Vector3 = contact - body.global_position
			if is_impulse:
				body.apply_impulse(contactForce, contactOffset)
			else:
				body.apply_force(contactForce, contactOffset)
	return

func _get_ground_friction_coef(contacts:Dictionary) -> float:
	var frictionCoef:float = 0.0
	for body in contacts.values():
		var this_bodys_friction:float = 1.0
		if body is RigidBody3D or body is StaticBody3D:
			if body.physics_material_override != null: 
				this_bodys_friction = body.physics_material_override.friction
		frictionCoef += this_bodys_friction
	return frictionCoef / contacts.size() if contacts.size() > 0 else 1.0

func _get_water_slowdown_coef() -> float:
	if not %waterRay.enabled or not %waterRay.is_colliding():
		return 1.0
	return lerp(physGroundWaterSlowCoef,1.0,mathUtils.rangefinder(%waterRay))

func _is_clamberable_ledge() -> bool:
	var forward:Vector3 = Vector3.UP.cross(%headPivot.global_basis.x).normalized() * playerWidth
	var lift:Vector3 = Vector3.UP * playerHeight * 0.75 if not stanceState == STANCE_STATE.CROUCHED else Vector3.UP * playerHeight * playerCrouchHeightCoef * 0.75
	var body:RID = get_rid()
	var test := PhysicsTestMotionParameters3D.new()
	var result := PhysicsTestMotionResult3D.new()
	
	# find a ledge in front of the player
	test.from = global_transform
	test.motion = forward
	if not PhysicsServer3D.body_test_motion(body, test, result):
		return false
	if rad_to_deg(result.get_collision_normal().angle_to(Vector3(0,1,0))) <= physMaxFloorAng:
		return false
	
	# check the space above the player and the ledge to confirm there's enough room for them to fit
	test.motion = lift
	if PhysicsServer3D.body_test_motion(body, test):
		return false
	test.from = test.from.translated(lift)
	test.motion = forward
	if PhysicsServer3D.body_test_motion(body, test):
		return false
	
	# check if there's a valid, walkable floor in the prospective area
	test.from = test.from.translated(forward)
	test.motion = -lift
	if not PhysicsServer3D.body_test_motion(body, test, result):
		return false
	return rad_to_deg(result.get_collision_normal().angle_to(Vector3(0,1,0))) <= physMaxFloorAng and result.get_travel().y > -lift.y

#########################################################################################################################################
### INTERACTION ###
#########################################################################################################################################

func _try_interact() -> void:
	if ACTIONS.interact and (%interactRay.is_colliding() or %interactShape.is_colliding()):
		pass
	return
