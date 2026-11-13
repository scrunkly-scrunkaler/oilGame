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
var playerCrouchSpeed:float = 8				# (def: 8.00) the rate at which the player transitions from standing to crouching, and vice-versa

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

var physBaseJumpImpulse:float = 5.39		# (def: 5.39) the base impulse force applied to the player during a jump (in meters per second)
var physJumpCooldownTime:float = 0.25		# (def: 0.15) how long after initiating a jump before the player is able to initiate another (in seconds)
var physJumpRecoverTime:float = 0.25		# (def: 0.10) how long after landing from a jump before the player is able to initiate another (in seconds)

var physMaxFloorAng:float = 47.5			# (def: 47.5) the maximum slope angle the player is able to walk on (in degrees)

var physSprintSpeedCoef:float = 1.40		# (def: 1.40) the coefficient of the player's base movespeed applied while the player is sprinting
var physCrouchSpeedCoef:float = 0.40		# (def: 0.40) the coefficient of the player's base movespeed applied while the player is crouching
var physWalkSpeedCoef:float = 0.50			# (def: 0.50) the coefficient of the player's base movespeed applied while the player is walking
var physSlowCrouchSpeedCoef:float = 0.25	# (def: 0.25) the coefficient of the player's base movespeed applied while the player is slow-crouching

### stair & slope handling ###

var physStepHeightPID = PID.new(150,0,7.5)	# (def: 150,0,7.5) the player's "hover" height is managed by a PID loop. Don't touch this unless you know what you're doing.
var physStepRadiusTrim = -0.04				# (def: -0.04) how far to bring the stepshapes in from the edge of the player's collision shape.
var physStepTargetHeightCoef = 0.50			# (def: 0.50) a coefficient of the legRays' total breadth which acts as the target height for physStepHeightPID
var physStepTargetHeightTrim = 0.105		# (def: 0.105) an additional "trim" value meant to adjust for the unavoidable "slop" introduced by using a PID loop without an integral value. Added on top of physStepTargetHeightCoef.

var physSlopeRepelForce = 150				# (def: 150) the scaling force that pushes the player away from surfaces that exceed the player's physMaxFloorAng. 
var physSlopeSpeedupCoef:float = 0.75		# (def: 1.00) the maximum speedup the player will experience when descending a walkable slope.
var physSlopeSlowdownCoef:float = 0.75		# (def: 0.75) the maximum slowdown the player will experience when ascending a walkable slope.

### extras ###

var zoomMagnificationMin:float = 1.1		# (def: 1.1) the minimum magnification possible while the player is zooming.
var zoomMagnificationMax:float = 3.0		# (def: 3.0) the maximum magnification possible while the player is zooming.
var zoomMagnificationSteps:int = 2			# (def: 2.0) the number of disctinct zoom levels between 
var zoomMagnificationSpeed:float = 10.0		# (def: 10.0) the rate at which the player transitions between zoom levels.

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
enum CROUCH_STATE {CROUCHING, UNCROUCHING, CROUCHED, NONE}
enum JUMP_STATE {JUMPING, LANDING, NONE}
enum ZOOM_STATE {ZOOMED, UNZOOMING, NONE}
var moveState:MOVEMENT_STATE = MOVEMENT_STATE.NONE:
	set(newState):
		if moveState != newState:
			var oldState := moveState
			moveState = newState
			SIGNALS.player_on_movestate_transition.emit(oldState, newState)
var crouchState:CROUCH_STATE = CROUCH_STATE.NONE:
	set(newState):
		if crouchState != newState:
			var oldState := crouchState
			crouchState = newState
			SIGNALS.player_on_crouchstate_transition.emit(oldState, newState)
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
var magnificationFactor:float = 1.0
var magnificationStep:int = 0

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

func _process(delta:float) -> void:
	_debug_tpp_transitioner(delta)
	_stance_cam_transitioner(delta)
	_zoom_cam_transitioner(delta)
	return

func _physics_process(delta:float) -> void:
	_update_rays()
	_stance_manager(delta)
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

#########################################################################################################################################
### SCRIPT CALLBACKS ###
#########################################################################################################################################

func _signal_connector() -> void:
	SIGNALS.player_on_movestate_transition.connect(_on_movestate_transition)
	SIGNALS.player_on_jumpstate_transition.connect(_on_jumpstate_transition)
	SIGNALS.player_on_crouchstate_transition.connect(_on_crouchstate_transition)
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
	var uncrouchHullHeight =  (tip_height * 2)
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
	
	%uncrouchHull.enabled = false
	%uncrouchHull.shape = mathUtils.create_custom_gem_shape(
		uncrouchHullHeight,
		playerWidth / 2,
		playerSides,
		playerTipAngle
	)
	%uncrouchHull.position.x = 0
	%uncrouchHull.position.y = (playerHeight * playerStepHeightCoef) + crouchHullHeight - (tip_height * 2)
	%uncrouchHull.position.z = 0
	%uncrouchHull.target_position.x = 0
	%uncrouchHull.target_position.y = standHullHeight - crouchHullHeight
	%uncrouchHull.target_position.z = 0
	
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
	return

### HELPER FUNCTIONS ###

func _create_ray_ring(
	prefix:String, 	# the naming convention of the downward-facing raycasts
	parent:Node3D, 	# the parent shape of the downward-facing raycasts
	length:float, 	# the length of the downward-facing raycasts
	height:float, 	# the height of the gem-shape
	radius:float, 	# the radius of the gem-shape
	sides:int, 		# the number of sides of the gem-shape
	sharpness:float,	# the sharpness of the gem-shape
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
			%headNeck.rotation_degrees.y += (-event.relative.x * SETTINGS.sensitivity)/45.457 # arbitrary number to force mouse sens figures to match source 1's
			%headNeck.rotation_degrees.x += (-event.relative.y * SETTINGS.sensitivity)/45.457 # arbitrary number to force mouse sens figures to match source 1's
			%headNeck.rotation_degrees.x = clamp(%headNeck.rotation_degrees.x,-90,90)
			
		if Input.is_action_just_pressed("Pause"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseButton and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	return

#########################################################################################################################################
### CAMEFFECTS ###
#########################################################################################################################################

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
	var camCrouchingHeight = camStandingHeight - camCrouchAdjust
	if crouchState in [CROUCH_STATE.CROUCHING, CROUCH_STATE.CROUCHED]:
		%headNeck.position.y = mathUtils.lerp_toward(%headNeck.position.y,camCrouchingHeight,playerCrouchSpeed*delta,camCrouchingHeight+(camCrouchAdjust*0.10))
	else:
		%headNeck.position.y = mathUtils.lerp_toward(%headNeck.position.y,camStandingHeight,playerCrouchSpeed*delta,camStandingHeight-(camCrouchAdjust*0.10))
	camCrouchProgressCoef = snapped(inverse_lerp(camStandingHeight,camCrouchingHeight,%headNeck.position.y),0.01)
	return

func _zoom_cam_transitioner(delta:float) -> void:
	var noZoom:float = SETTINGS.player_fov
	var minZoom:float = noZoom / zoomMagnificationMin
	var maxZoom:float = noZoom / zoomMagnificationMax
	var stepZoom:float = (minZoom - maxZoom) / zoomMagnificationSteps
	if ACTIONS.secondaryfire:
		zoomState = ZOOM_STATE.ZOOMED
		if ACTIONS.zoomin and magnificationStep < zoomMagnificationSteps:
			magnificationStep += 1
		elif ACTIONS.zoomout and magnificationStep > 0:
			magnificationStep -= 1
		var target = minZoom - (stepZoom * magnificationStep)
		%headEyes.fov = lerp(%headEyes.fov,target,zoomMagnificationSpeed*delta)
	else:
		magnificationStep = 0
		if %headEyes.fov != noZoom:
			%headEyes.fov = mathUtils.lerp_toward(%headEyes.fov,noZoom,zoomMagnificationSpeed*delta,noZoom - (noZoom - minZoom) * 0.1)
			zoomState = ZOOM_STATE.UNZOOMING
		else:
			zoomState = ZOOM_STATE.NONE
	magnificationFactor = snapped(noZoom / %headEyes.fov,0.1)
	return

#########################################################################################################################################
### MOVEMENT ###
#########################################################################################################################################

func _grounded_movement_handler(delta:float) -> void:
	_grounded_locomotion(delta)
	_grounded_slope_repel()
	_grounded_jump()
	return

func _aerial_movement_handler(delta:float) -> void:
	_aerial_locomotion(delta)
	return

func _swimming_movement_handler(delta:float) -> void:
	_swimming_locomotion(delta)
	return

func _treading_movement_handler(delta:float) -> void:
	return

func _noclip_movement_handler(delta:float) -> void:
	_noclip_locomotion(delta)
	return

func _on_movestate_transition(oldState:MOVEMENT_STATE, newState:MOVEMENT_STATE) -> void:
	# noclip resetters
	if newState == MOVEMENT_STATE.NOCLIP:
		jumpState = JUMP_STATE.NONE
		crouchState = CROUCH_STATE.NONE
		%standHull.disabled = true
		%crouchHull.disabled = true
		%uncrouchHull.enabled = false
		for legRay in legRays["IDs"]:
			legRay.enabled = false
	if oldState == MOVEMENT_STATE.NOCLIP:
		%standHull.disabled = false
		%crouchHull.disabled = true
		%uncrouchHull.enabled = true
		for legRay in legRays["IDs"]:
			legRay.enabled = true
	# jumping
	if oldState == MOVEMENT_STATE.AERIAL and newState == MOVEMENT_STATE.GROUNDED:
		jumpState = JUMP_STATE.LANDING
	return

func _on_jumpstate_transition(oldState:JUMP_STATE, newState:JUMP_STATE) -> void:
	if moveState == MOVEMENT_STATE.NOCLIP:
		return
	if newState == JUMP_STATE.JUMPING:
		jumpLockout = physJumpCooldownTime
	if newState == JUMP_STATE.LANDING:
		jumpLockout = physJumpRecoverTime
	return

func _on_crouchstate_transition(oldState:CROUCH_STATE, newState:CROUCH_STATE) -> void:
	if moveState == MOVEMENT_STATE.NOCLIP:
		return
	if newState == CROUCH_STATE.CROUCHED:
		%standHull.disabled = true
		%crouchHull.disabled = false
		%uncrouchHull.enabled = true
	else:
		%standHull.disabled = false
		%crouchHull.disabled = true
		%uncrouchHull.enabled = false
	return

func _stance_manager(delta:float) -> void:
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
	if jumpLockout > 0.0:
		jumpLockout = max(jumpLockout - delta,0.0)
	if not jumpLockout:
		jumpState = JUMP_STATE.NONE
	
	# crouching
	if ACTIONS.crouch and _can_crouch() and camCrouchProgressCoef < 1:
		crouchState = CROUCH_STATE.CROUCHING
	elif not ACTIONS.crouch and _can_stand() and camCrouchProgressCoef > 0:
		crouchState = CROUCH_STATE.UNCROUCHING
	elif camCrouchProgressCoef == 1 and _can_crouch():
		crouchState = CROUCH_STATE.CROUCHED
	else:
		crouchState = CROUCH_STATE.NONE
	
	return

#### GROUNDED ###########################################################################################################################

func _grounded_locomotion(delta:float) -> void:
	## general non-specialized grounded locomotion (with integrated hover suspension)
	
	# first, we determine the raw horizontal direction the player is attempting to move
	var inputDir = Vector3(-ACTIONS.axisLFTRGT,0,-ACTIONS.axisFWDBCK).normalized()
	var targetDir:Vector3
	targetDir.x = (inputDir.z * -%headNeck.global_basis.x.z) + (inputDir.x * %headNeck.global_basis.x.x)
	targetDir.y = 0
	targetDir.z = (inputDir.z * %headNeck.global_basis.x.x) + (inputDir.x * %headNeck.global_basis.x.z)
	
	# then, we align that horizontal vector along the slope of the ground beneath the player, so they will naturally rise when climbing slopes and fall when descending.
	if legRays["virtual normal"].y > 0.0:
		targetDir.y = -targetDir.dot(legRays["virtual normal"]) / legRays["virtual normal"].y
		targetDir = targetDir.normalized()
	
	# next, we determine the speed the player wants to move at
	var targetMoveSpeedCoef:float
	if ACTIONS.sprint and not crouchState in [CROUCH_STATE.CROUCHING, CROUCH_STATE.CROUCHED]:
		targetMoveSpeedCoef = physSprintSpeedCoef
	elif ACTIONS.walk and crouchState in [CROUCH_STATE.CROUCHING,CROUCH_STATE.CROUCHED]:
		targetMoveSpeedCoef = physSlowCrouchSpeedCoef
	elif crouchState in [CROUCH_STATE.CROUCHING,CROUCH_STATE.CROUCHED]:
		targetMoveSpeedCoef = physCrouchSpeedCoef
	elif ACTIONS.walk:
		targetMoveSpeedCoef = physWalkSpeedCoef
	else:
		targetMoveSpeedCoef = 1.0
	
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
	
	# combine all the speed modifiers together to get a final target speed the player wants to move at
	var targetSpd:float
	targetSpd = targetMoveSpeedCoef * slopeSpeedCoef * physBaseGroundSpeed
	
	# next, we handle acceleration (locomotion) and deceleration (friction)
	var currentVelocity:Vector3 = self.linear_velocity - legRays["surface velocity"]
	var currentSpd:float
	currentSpd = currentVelocity.length()
	var targetVelocity:Vector3
	targetVelocity = currentVelocity
	var physGroundFrictionCoef = _get_ground_friction_coef(legRays["contacts"])
	
	# friction
	if currentSpd > 0 and physBaseGroundDecelCoef > 0: # only apply friction if the player is moving and friction is set
		var decelDelta:float = max(currentSpd, physGroundMinDecelSpeed) * physBaseGroundDecelCoef * physGroundFrictionCoef * delta # determine how much the player's speed could change from deceleration this frame.
		var newSpd:float = max(currentSpd - decelDelta, 0.0) # calculate the player's new speed after applying the delta to their current speed.
		var newSpdCoef:float = newSpd/currentSpd # convert the new speed to a coefficient to skip needing to figure out the player's current heading.
		targetVelocity = targetVelocity * newSpdCoef # apply the new speed to the player's target velocity
	
	# locomotion
	if targetDir != Vector3(0,0,0) and physBaseGroundAccelCoef > 0: # only apply acceleration if the player is trying to move and can move.
		var relativeSpd:float = targetVelocity.dot(targetDir) # determine the player's current speed in relation to their desired heading
		var requiredSpd:float = targetSpd - relativeSpd # determine how much speed would be required to reach the target speed this frame
		if requiredSpd > 0 and currentSpd < targetSpd: # only try to apply an accelerative force to the player if they're not already moving at or faster than their target speed.
			var baseAccelDelta:float = physBaseGroundSpeed * physBaseGroundAccelCoef * physGroundFrictionCoef * min(targetMoveSpeedCoef,1.0) * delta # determine how much the player's speed could change from acceleration this frame
			var accelDelta:float = min(baseAccelDelta, requiredSpd) # cap the delta if it would cause the player to exceed their target speed
			targetVelocity = targetVelocity + (targetDir * accelDelta) # apply the new speed to the player's target velocity

	# lastly, we handle the player's hover/stair-handling
	var speedLimit:float = max(targetSpd,targetVelocity.length())
	var hoverAccel:float = physStepHeightPID.update(physStepTargetHeightCoef+physStepTargetHeightTrim,legRays["shortest ray"],delta)
	targetVelocity.y += (hoverAccel - get_gravity().length()) * delta # remove gravity here so gravity's acceleration doesn't eat into the player's maximum speed.
	targetVelocity = targetVelocity.limit_length(speedLimit) # integrate hover acceleration into the final target vector such that it doesn't add additional speed if the player is already travelling at their maximum velocity
	
	# finally, we apply everything we calculated onto the player.
	var force:Vector3
	force = ((targetVelocity + legRays["surface velocity"]) - self.linear_velocity) / delta # determine how much force is required to reach the target velocity from the player's current velocity this frame.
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
	
	# first, determine the direction the player is attempting to move
	var inputDir = Vector3(-ACTIONS.axisLFTRGT,0,-ACTIONS.axisFWDBCK).normalized()
	var targetDir:Vector3
	targetDir.x = (inputDir.z * -%headNeck.global_basis.x.z) + (inputDir.x * %headNeck.global_basis.x.x)
	targetDir.y = 0
	targetDir.z = (inputDir.z * %headNeck.global_basis.x.x) + (inputDir.x * %headNeck.global_basis.x.z)
	
	# then, determine the speed the player wants to move at (ignoring sprint, since the player cannot sprint in the air)
	var targetMoveSpeedCoef:float
	if ACTIONS.walk and crouchState in [CROUCH_STATE.CROUCHING,CROUCH_STATE.CROUCHED]:
		targetMoveSpeedCoef = physSlowCrouchSpeedCoef
	elif crouchState in [CROUCH_STATE.CROUCHING,CROUCH_STATE.CROUCHED]:
		targetMoveSpeedCoef = physCrouchSpeedCoef
	elif ACTIONS.walk:
		targetMoveSpeedCoef = physWalkSpeedCoef
	else:
		targetMoveSpeedCoef = 1.0
	
	var targetSpd:float
	targetSpd = targetMoveSpeedCoef * physBaseAirSpeed
	
	# next, we handle acceleration (locomotion) and deceleration (friction)
	var currentVelocity:Vector3
	currentVelocity.x = self.linear_velocity.x
	currentVelocity.y = 0
	currentVelocity.z = self.linear_velocity.z
	
	var currentSpd:float
	currentSpd = currentVelocity.length()
		
	var targetVelocity:Vector3
	targetVelocity = currentVelocity
	
	# friction (will be skipped if physBaseAirDecelCoef = 0)
	if currentSpd > 0 and physBaseAirDecelCoef > 0: # only apply friction if the player is moving and friction is set
		var decelDelta:float = currentSpd * physBaseAirDecelCoef * delta # determine how much the player's speed could change from deceleration this frame.
		var newSpd:float = max(currentSpd - decelDelta, 0.0) # calculate the player's new speed after applying the delta to their current speed.
		var newSpdCoef:float = newSpd/currentSpd # convert the new speed to a coefficient to skip needing to figure out the player's current heading.
		targetVelocity.x = targetVelocity.x * newSpdCoef # ]
		targetVelocity.z = targetVelocity.z * newSpdCoef # ]--- apply the new speed to the player's target velocity
	
	# locomotion
	if targetDir != Vector3(0,0,0) and physBaseAirAccelCoef > 0: # only apply acceleration if the player is trying to move and can move.
		var relativeSpd:float = targetVelocity.dot(targetDir) # determine the player's current speed in relation to their desired heading
		var requiredSpd:float = targetSpd - relativeSpd # determine how much speed would be required to reach the target speed this frame
		if requiredSpd > 0: # only try to apply an accerlative force to the player if they're not already moving at or faster than their target speed.
			var baseAccelDelta:float = physBaseGroundSpeed * physBaseAirAccelCoef * min(targetMoveSpeedCoef,1.0) * delta # determine how much the player's speed could change from acceleration this frame
			var accelDelta:float = min(baseAccelDelta, requiredSpd) # cap the delta if it would cause the player to exceed their target speed
			targetVelocity.x = targetVelocity.x + (targetDir.x * accelDelta) # ]
			targetVelocity.z = targetVelocity.z + (targetDir.z * accelDelta) # ]--- apply the new speed to the player's target velocity
	
	# finally, we apply everything we calculated onto the player.
	var force:Vector3
	force.x = (targetVelocity.x - currentVelocity.x) / delta # ]
	force.y = 0                                              # ]--- determine how much force is required to reach the target velocity from the player's current velocity this frame.
	force.z = (targetVelocity.z - currentVelocity.z) / delta # ]
	self.apply_force(force * self.mass) # apply the force, accounting for the mass of the player's body.
	return

#### SWIMMING ###########################################################################################################################

func _swimming_locomotion(delta:float) -> void:
	## general non-specialized waterbourne locomotion
	
	# first, determine the direction the player is attempting to move
	var inputDir = Vector3(ACTIONS.axisLFTRGT,ACTIONS.axisUPDOWN,ACTIONS.axisFWDBCK).normalized()
	var targetDir:Vector3
	targetDir.x = (inputDir.z * -%headNeck.global_basis.z.x) + (inputDir.x * -%headNeck.global_basis.x.x) + (inputDir.y * %headNeck.global_basis.y.x)
	targetDir.y = (inputDir.z * -%headNeck.global_basis.z.y) + (inputDir.x * -%headNeck.global_basis.x.y) + (inputDir.y * %headNeck.global_basis.y.y)
	targetDir.z = (inputDir.z * -%headNeck.global_basis.z.z) + (inputDir.x * -%headNeck.global_basis.x.z) + (inputDir.y * %headNeck.global_basis.y.z)
	
	# then, determine the speed the player wants to move at (no crouch because that's how you descend while swimming)
	var targetMoveSpeedCoef:float
	if ACTIONS.sprint:
		targetMoveSpeedCoef = physSprintSpeedCoef
	elif ACTIONS.walk:
		targetMoveSpeedCoef = physWalkSpeedCoef
	else:
		targetMoveSpeedCoef = 1.0
	
	var targetSpd:float
	targetSpd = targetMoveSpeedCoef * physBaseSwimSpeed
	
	# next, we handle acceleration (locomotion) and deceleration (friction)
	var currentVelocity:Vector3
	currentVelocity.x = self.linear_velocity.x
	currentVelocity.y = self.linear_velocity.y
	currentVelocity.z = self.linear_velocity.z
	
	var currentSpd:float
	currentSpd = currentVelocity.length()
		
	var targetVelocity:Vector3
	targetVelocity = currentVelocity
	
	# friction
	if currentSpd > 0 and physBaseSwimDecelCoef > 0: # only apply friction if the player is moving and friction is set
		var decelDelta:float = currentSpd * physBaseSwimDecelCoef * delta # determine how much the player's speed could change from deceleration this frame.
		var newSpd:float = max(currentSpd - decelDelta, 0.0) # calculate the player's new speed after applying the delta to their current speed.
		var newSpdCoef:float = newSpd/currentSpd # convert the new speed to a coefficient to skip needing to figure out the player's current heading.
		targetVelocity.x = targetVelocity.x * newSpdCoef # ]
		targetVelocity.y = targetVelocity.y * newSpdCoef # ]
		targetVelocity.z = targetVelocity.z * newSpdCoef # ]--- apply the new speed to the player's target velocity
	
	# locomotion
	if targetDir != Vector3(0,0,0) and physBaseSwimAccelCoef > 0: # only apply acceleration if the player is trying to move and can move.
		var relativeSpd:float = targetVelocity.dot(targetDir) # determine the player's current speed in relation to their desired heading
		var requiredSpd:float = targetSpd - relativeSpd # determine how much speed would be required to reach the target speed this frame
		if requiredSpd > 0: # only try to apply an accerlative force to the player if they're not already moving at or faster than their target speed.
			var baseAccelDelta:float = physBaseSwimSpeed * physBaseSwimAccelCoef * min(targetMoveSpeedCoef,1.0) * delta # determine how much the player's speed could change from acceleration this frame
			var accelDelta:float = min(baseAccelDelta, requiredSpd) # cap the delta if it would cause the player to exceed their target speed
			targetVelocity.x = targetVelocity.x + (targetDir.x * accelDelta) # ]
			targetVelocity.y = targetVelocity.y + (targetDir.y * accelDelta) # ]
			targetVelocity.z = targetVelocity.z + (targetDir.z * accelDelta) # ]--- apply the new speed to the player's target velocity
	
	# since we're swimming, we want the player to sink if they're not actively moving.
	var stoppedDownforce:float
	if currentSpd < physBaseSwimSpeed * physSlowCrouchSpeedCoef:
		stoppedDownforce = 0.7
	else:
		stoppedDownforce = 1.0
	
	# finally, we apply everything we calculated onto the player.
	var force:Vector3
	force.x = (targetVelocity.x - currentVelocity.x) / delta
	force.y = ((targetVelocity.y - currentVelocity.y) / delta) + (physBaseGravity * stoppedDownforce)
	force.z = (targetVelocity.z - currentVelocity.z) / delta
	self.apply_force(force * self.mass) # apply the force, accounting for the mass of the player's body.
	return

#### TREADING ###########################################################################################################################



#### NOCLIP #############################################################################################################################

func _noclip_locomotion(delta:float) -> void:
	## general non-specialized noclip locomotion
	
	# first, determine the direction the player is attempting to move
	var inputDir = Vector3(ACTIONS.axisLFTRGT,ACTIONS.axisUPDOWN,ACTIONS.axisFWDBCK).normalized()
	var targetDir:Vector3
	targetDir.x = (inputDir.z * -%headNeck.global_basis.z.x) + (inputDir.x * -%headNeck.global_basis.x.x) + (inputDir.y * %headNeck.global_basis.y.x)
	targetDir.y = (inputDir.z * -%headNeck.global_basis.z.y) + (inputDir.x * -%headNeck.global_basis.x.y) + (inputDir.y * %headNeck.global_basis.y.y)
	targetDir.z = (inputDir.z * -%headNeck.global_basis.z.z) + (inputDir.x * -%headNeck.global_basis.x.z) + (inputDir.y * %headNeck.global_basis.y.z)
	
	# then, determine the speed the player wants to move at (no crouch because that's how you descend in noclip)
	var targetMoveSpeedCoef:float
	if ACTIONS.sprint:
		targetMoveSpeedCoef = physSprintSpeedCoef
	elif ACTIONS.walk:
		targetMoveSpeedCoef = physSlowCrouchSpeedCoef
	else:
		targetMoveSpeedCoef = 1.0
	
	var targetSpd:float
	targetSpd = targetMoveSpeedCoef * physBaseNoclipSpeed
	
	# next, we handle acceleration (locomotion) and deceleration (friction)
	var currentVelocity:Vector3
	currentVelocity.x = self.linear_velocity.x
	currentVelocity.y = self.linear_velocity.y
	currentVelocity.z = self.linear_velocity.z
	
	var currentSpd:float
	currentSpd = currentVelocity.length()
		
	var targetVelocity:Vector3
	targetVelocity = currentVelocity
	
	# friction (may be skipped if physBaseNoclipDecelCoef = 0)
	if currentSpd > 0 and physBaseNoclipDecelCoef > 0: # only apply friction if the player is moving and friction is set
		var decelDelta:float = currentSpd * physBaseNoclipDecelCoef * delta # determine how much the player's speed could change from deceleration this frame.
		var newSpd:float = max(currentSpd - decelDelta, 0.0) # calculate the player's new speed after applying the delta to their current speed.
		var newSpdCoef:float = newSpd/currentSpd # convert the new speed to a coefficient to skip needing to figure out the player's current heading.
		targetVelocity = targetVelocity * newSpdCoef # apply the new speed to the player's target velocity
	
	# locomotion
	if targetDir != Vector3(0,0,0) and physBaseNoclipAccelCoef > 0: # only apply acceleration if the player is trying to move and can move.
		var relativeSpd:float = targetVelocity.dot(targetDir) # determine the player's current speed in relation to their desired heading
		var requiredSpd:float = targetSpd - relativeSpd # determine how much speed would be required to reach the target speed this frame
		if requiredSpd > 0: # only try to apply an accerlative force to the player if they're not already moving at or faster than their target speed.
			var baseAccelDelta:float = physBaseNoclipSpeed * physBaseNoclipAccelCoef * min(targetMoveSpeedCoef,1.0) * delta # determine how much the player's speed could change from acceleration this frame
			var accelDelta:float = min(baseAccelDelta, requiredSpd) # cap the delta if it would cause the player to exceed their target speed
			targetVelocity = targetVelocity + (targetDir * accelDelta) # apply the new speed to the player's target velocity
	
	# finally, we apply everything we calculated onto the player.
	var force:Vector3
	force = ((targetVelocity - currentVelocity) / delta) - get_gravity() # determine how much force is required to reach the target velocity from the player's current velocity this frame.
	self.apply_force(force * self.mass) # apply the force, accounting for the mass of the player's body.
	return

### HELPER FUNCTIONS ####################################################################################################################

func _can_stand() -> bool:
	return not %uncrouchHull.is_colliding()

func _can_crouch() -> bool:
	if moveState == MOVEMENT_STATE.NOCLIP:
		return false
	if moveState == MOVEMENT_STATE.SWIMMING and not _is_on_floor():
		return false
	return true

func _is_on_floor() -> bool:
	if jumpState == JUMP_STATE.JUMPING:
		return false
	for legRay in legRays["IDs"]:
		var floorNormal:float = rad_to_deg(legRay.get_collision_normal().angle_to(Vector3(0,1,0)))
		if legRay.is_colliding() and floorNormal <= physMaxFloorAng:
			if moveState == MOVEMENT_STATE.AERIAL and legRays["shortest ray"] >= (physStepTargetHeightCoef+physStepTargetHeightTrim):
				return false
			else:
				return true
	return false

func _is_in_water() -> bool:
	return false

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
	legRays["virtual normal"] = _get_virtual_normal()
	legRays["contacts"] = contacts
	legRays["surface velocity"] = surfaceVelocity
	return

func _get_virtual_normal() -> Vector3:
	## the "virtual normal" is the approximated slope beneath the player calculated using data gathered from the collisions
	## captured by the player's ring of "legRay" raycasts. this is useful because it means uneven or otherwise non-planar surfaces
	## can be still treated as planar. this means things like stairs can now be automatically treated like a ramp, as though you
	## manually placed an invisible ramp there in the map editor.
	
	# first, gather each valid collision point into a new array
	var points:Array[Vector3] = []
	for legRay:RayCast3D in legRays["IDs"]:
		var normal:float = rad_to_deg(legRay.get_collision_normal().angle_to(Vector3(0,1,0)))
		if legRay.is_colliding() and normal <= physMaxFloorAng:
			points.append(to_local(legRay.get_collision_point()))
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

#########################################################################################################################################
### INTERACTION ###
#########################################################################################################################################
