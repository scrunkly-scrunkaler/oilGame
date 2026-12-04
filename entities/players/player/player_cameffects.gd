extends Node
@export var player:RigidBody3D
## player_cameffects includes everything pertaining to the camera (besides looking around, which is contained in mouselook)

### adjustables ###

var tppOffsetX:float = 0.00				# (def: 0.00) the left/right offset from center while in debug TPP mode (in meters)
var tppOffsetY:float = -0.25			# (def: -0.25) the up/down offset from center while in debug TPP mode (in meters)
var tppOffsetZ:float = 2.00				# (def: 2.00) the forward/backward offset from center while in debug TPP mode (in meters)
var tppTransitionSpeed:float = 13.30	# (def: 13.30) the rate at which the camera transitions between perspectives

var zoomMin:float = 1.1						# (def: 1.1) the minimum magnification possible while the player is zooming.
var zoomMax:float = 3.0						# (def: 3.0) the maximum magnification possible while the player is zooming.
var zoomSteps:int = 1						# (def: 1.0) the number of disctinct zoom levels between zoomMin and zoomMax
var zoomSpeed:float = 10.0					# (def: 10.0) the rate at which the player transitions between zoom levels.

var camTrackingSpeed:float = 6.0			# (def: 6.0) the rate at which the player's eyes track whatever they're manipulating
var camTrackingDeadzone:float = 12.0		# (def: 12.0) the deadzone before the player starts tracking whatever they're manipulating (in degrees)

### intermediaries ###

var zoomFactor:float = 1.0
var zoomStep:int = 0
var zoomActive:bool = false

#########################################################################################################################################

func debug_tpp_transitioner(delta:float) -> void:
	var tppOffset:Vector3 = Vector3(tppOffsetX,tppOffsetY,tppOffsetZ)
	if ACTIONS.thirdperson:
		if %headEyes.position != tppOffset:
			%headEyes.position = mathUtils.lerp_toward(%headEyes.position,tppOffset,tppTransitionSpeed*delta,tppOffset*0.9)
	elif %headEyes.position != Vector3.ZERO:
		%headEyes.position = mathUtils.lerp_toward(%headEyes.position,Vector3.ZERO,tppTransitionSpeed*delta,tppOffset*0.1)
	return

func zoom_cam_transitioner(delta:float) -> void:
	var eyes:Camera3D = %camera
	var noZoom:float = SETTINGS.player_fov
	var minZoom:float = noZoom / zoomMin
	var targetFov:float = noZoom

	if ACTIONS.secondaryfire:
		if ACTIONS.just_pressed(&"zoomin"):
			if zoomStep <= zoomSteps:
				zoomStep += 1
			elif SETTINGS.cycle_zoom:
				zoomStep = 0
		elif ACTIONS.just_pressed(&"zoomout") and zoomStep > 0:
			zoomStep -= 1
	
		var maxZoom:float = noZoom / zoomMax
		var stepSize:float = (minZoom - maxZoom) / (zoomSteps + 1)
		targetFov = minZoom - stepSize * zoomStep
	else:
		zoomStep = 0
	
	if not is_equal_approx(eyes.fov,targetFov):
		if ACTIONS.secondaryfire:
			eyes.fov = lerpf(eyes.fov,targetFov,zoomSpeed*delta)
		else:
			var threshold:float = noZoom - (noZoom - minZoom) * 0.1
			eyes.fov = mathUtils.lerp_toward(eyes.fov,targetFov,zoomSpeed*delta,threshold)
	
	var newFactor:float = snappedf(noZoom / eyes.fov,0.1)
	if newFactor != zoomFactor:
		zoomFactor = newFactor
		player.zoom_factor_changed.emit(zoomFactor)
	
	var isZoomActive:bool = ACTIONS.secondaryfire or not is_equal_approx(eyes.fov,noZoom)
	if zoomActive != isZoomActive:
		zoomActive = isZoomActive
		if zoomActive:
			player.entered_zoom.emit()
		else:
			player.exited_zoom.emit()
	return

func zoom(delta:float) -> void:
	return

func view_roll(delta:float) -> void:
	return

func manipulatable_cam_tracking(delta:float) -> void:
	var target:Manipulatable = %interaction.active_interactable as Manipulatable
	if %mouselook.mouseState == %mouselook.MOUSE_STATE.INTERACT and is_instance_valid(%interaction.active_interactable):
		var targetPoint:Vector3 = target.moving_body.to_global(target.manip_point)
		var targetDir:Vector3 = targetPoint - %headEyes.global_position
		if not targetDir.is_zero_approx():
			var eyesForward:Vector3 = -%headEyes.global_basis.z.normalized()
			var angleDifference:float = eyesForward.angle_to(targetDir.normalized())
			var deadzone:float = deg_to_rad(camTrackingDeadzone)
			if angleDifference <= deadzone:
				return
			targetDir = eyesForward.slerp(targetDir.normalized(),(angleDifference - deadzone)/angleDifference)
			var direction:Vector3 = %headNeck.global_basis.inverse() * targetDir
			var distanceHoriz:float = Vector2(direction.x,direction.z).length()
			var targetYaw:float = %headPivot.rotation.y
			if not is_zero_approx(distanceHoriz):
				targetYaw = atan2(-direction.x,-direction.z)
			var targetPitch:float = atan2(direction.y,distanceHoriz)
			%headPivot.rotation.y = lerp_angle(%headPivot.rotation.y,targetYaw,camTrackingSpeed*delta)
			%headPivot.rotation.x = lerp_angle(%headPivot.rotation.x,targetPitch,camTrackingSpeed*delta)
	return
