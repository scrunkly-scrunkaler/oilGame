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
var playerTPPOffsetY:float = -0.75			# (def: -0.25) the up/down offset from center while in debug TPP mode (in meters)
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

var physGroundMinDecelSpeed:float = 1.91	# (def: 1.91) the minimum speed at which the player can travel before decelerative forces become stronger than usual. Think of this as the player "catching their stepShapeing" as they slide to a stop. (in meters per second).

var physBaseJumpImpulse:float = 5.39		# (def: 5.39) the base impulse force applied to the player during a jump (in meters per second)
var physJumpCooldownTime:float = 0.15		# (def: 0.15) how long after initiating a jump before the player is able to initiate another (in seconds)
var physJumpRecoverTime:float = 0.10		# (def: 0.10) how long after landing from a jump before the player is able to initiate another (in seconds)

var physMaxFloorAng:float = 47.5			# (def: 47.5) the maximum slope angle the player is able to walk on (in degrees)

var physSprintSpeedCoef:float = 1.40		# (def: 1.40) the coefficient of the player's base movespeed applied while the player is sprinting
var physCrouchSpeedCoef:float = 0.40		# (def: 0.40) the coefficient of the player's base movespeed applied while the player is crouching
var physWalkSpeedCoef:float = 0.50			# (def: 0.50) the coefficient of the player's base movespeed applied while the player is walking
var physSlowCrouchSpeedCoef:float = 0.25	# (def: 0.25) the coefficient of the player's base movespeed applied while the player is slow-crouching

### stair & slope handling ###

var physStepHeightPID = PID.new(150,0,15)	# (def: 150,0,15) the player's "hover" height is managed by a PID loop. Don't touch this unless you know what you're doing.
var physStepRadiusTrim = -0.04				# (def: -0.04) how far to bring the stepshapes in from the edge of the player's collision shape.
var physStepTargetHeightCoef = 0.50			# (def: 0.50) a coefficient of the legRays' total breadth which acts as the target height for physStepHeightPID
var physStepTargetHeightTrim = 0.105		# (def: 0.105) an additional "trim" value meant to adjust for the unavoidable "slop" introduced by using a PID loop without an integral value. Added on top of physStepTargetHeightCoef.

var physSlopeRepelForce = 120				# (def: 10.0) the scaling force that pushes the player away from surfaces that exceed the player's physMaxFloorAng. 
var physSlopeSpeedupCoef:float = 1.00		# (def: 1.00) the maximum speedup the player will experience when descending a walkable slope.
var physSlopeSlowdownCoef:float = 0.75		# (def: 0.75) the maximum slowdown the player will experience when ascending a walkable slope.

### intermediaries ###

var legRays:Dictionary = {
	"IDs":([]),
	"lengths":([]),
	"shortest ray":1,
	"longest ray":0,
	"average height":0,
	"average normal":Vector3(0,0,0),
	"virtual normal":Vector3(0,0,0)
}
enum MOVEMENT_STATE {GROUNDED, AERIAL, SWIMMING, TREADING, NOCLIP, NONE}
enum CROUCH_STATE {CROUCHING, CROUCHED, UNCROUCHING, NONE}
enum JUMP_STATE {JUMPING, LANDING, NONE}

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
	_mouse_handler(event)
	return

func _process(delta:float) -> void:
	_debug_tpp_transitioner(delta)
	return

func _physics_process(delta:float) -> void:
	return

#########################################################################################################################################
### ASSEMBLY ###
#########################################################################################################################################

func _player_assembly() -> void:
	self.mass = playerMass
	%headEyes.fov = SETTINGS.cameraFOV
	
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
	%uncrouchHull.position.y = playerHeight - (uncrouchHullHeight / 2)
	%uncrouchHull.position.z = 0
	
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
			%headYaw.rotation_degrees.y += (-event.relative.x * SETTINGS.sensitivity)/45.457 # arbitrary number to force mouse sens figures to match source 1's
			%headPitch.rotation_degrees.x += (-event.relative.y * SETTINGS.sensitivity)/45.457 # arbitrary number to force mouse sens figures to match source 1's
			%headPitch.rotation_degrees.x = clamp(%headPitch.rotation_degrees.x,-90,90)
			
		if Input.is_action_just_pressed("Pause"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseButton and event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	return

#########################################################################################################################################
### INTERACTION ###
#########################################################################################################################################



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

#########################################################################################################################################
### MOVEMENT ###
#########################################################################################################################################

#### GROUNDED ###########################################################################################################################
#### AERIAL #############################################################################################################################
#### SWIMMING ###########################################################################################################################
#### TREADING ###########################################################################################################################
#### NOCLIP #############################################################################################################################
### HELPER FUNCTIONS ###
func _update_rays() -> void:
	## update all data concerning legRays
	var height:float = 0
	var minHeight:float = 1
	var maxHeight:float = 0
	var avgHeight:float = 0
	var avgNormal:Vector3 = Vector3(0,0,0)
	var validRays:float = 0
	for legRay in legRays["IDs"]:
		var normal:float = rad_to_deg(legRay.get_collision_normal().angle_to(Vector3(0,1,0)))
		if legRay.is_colliding() and normal <= physMaxFloorAng: # do not consider rays that aren't colliding or valid.
			validRays += 1
			height = mathUtils.rangefinder(legRay)
			legRays["lengths"].append(height)
			minHeight = min(height,minHeight)
			maxHeight = max(height,maxHeight)
			avgHeight = avgHeight + height
			avgNormal = avgNormal + legRay.get_collision_normal()
	avgHeight = avgHeight / validRays if validRays > 0 else 1.0
	avgNormal = avgNormal / validRays if validRays > 0 else Vector3(0,1,0)
	legRays["shortest ray"] = minHeight
	legRays["longest ray"] = maxHeight
	legRays["average height"] = avgHeight
	legRays["average normal"] = avgNormal
	legRays["virtual normal"] = _get_virtual_normal()
	return

func _get_virtual_normal() -> Vector3:
	## the "virtual normal" is the approximated slope beneath the player calculated using data gathered from the collisions
	## captured by the player's ring of "legRay" raycasts. this is useful because it means uneven or otherwise non-planar surfaces
	## can be still treated as planar. this means things like stairs can now be automatically treated like a ramp, as though you
	## manually placed an invisible ramp there in the map editor.
	
	# first, gather each valid collision point into a new array
	var points:Array[Vector3] = []
	for legRay:RayCast3D in legRays["IDs"]:
		if legRay.is_colliding():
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
	if absf(determinant) < 0.000001:
		return legRays["average normal"]
	
	var a:float = ((xy * zz) - (zy * xz)) / determinant
	var b:float = ((zy * xx) - (xy * xz)) / determinant
	
	# arrange the results into a normal local to the player
	var localNormal:Vector3 = Vector3(-a, 1, -b).normalized()
	
	# convert the normal back to world space
	return (global_basis * localNormal).normalized()
