extends Node
@export var player:RigidBody3D

### adjustables ###

var tppOffsetX:float = 0.00				# (def: 0.00) the left/right offset from center while in debug TPP mode (in meters)
var tppOffsetY:float = -0.25			# (def: -0.25) the up/down offset from center while in debug TPP mode (in meters)
var tppOffsetZ:float = 2.00				# (def: 2.00) the forward/backward offset from center while in debug TPP mode (in meters)
var tppTransitionSpeed:float = 13.30	# (def: 13.30) the rate at which the camera transitions between perspectives

var zoomMin:float = 1.1						# (def: 1.1) the minimum magnification possible while the player is zooming.
var zoomMax:float = 3.0						# (def: 3.0) the maximum magnification possible while the player is zooming.
var zoomSteps:int = 1						# (def: 1.0) the number of disctinct zoom levels between zoomMin and zoomMax
var zoomSpeed:float = 10.0					# (def: 10.0) the rate at which the player transitions between zoom levels.

### intermediaries ###

enum ZOOM_STATE {ZOOMED, UNZOOMING, NONE}
var zoomState:ZOOM_STATE = ZOOM_STATE.NONE:
	set(newState):
		if zoomState != newState:
			var oldState := zoomState
			zoomState = newState
			SIGNALS.player_on_zoomstate_transition.emit(oldState, newState)

var zoomFactor:float = 1.0
var zoomStep:int = 0

#########################################################################################################################################

func debug_tpp_transitioner(delta:float) -> void:
	var tppOffset:Vector3 = Vector3(tppOffsetX,tppOffsetY,tppOffsetZ)
	if ACTIONS.thirdperson:
		%headEyes.position = mathUtils.lerp_toward(%headEyes.position,tppOffset,tppTransitionSpeed*delta,tppOffset*0.9)
	else:
		%headEyes.position = mathUtils.lerp_toward(%headEyes.position,Vector3.ZERO,tppTransitionSpeed*delta,tppOffset*0.1)
	return

func zoom_cam_transitioner(delta:float) -> void:
	var noZoom:float = SETTINGS.player_fov
	var minZoom:float = noZoom / zoomMin
	var maxZoom:float = noZoom / zoomMax
	var zoom_step:float = (minZoom - maxZoom) / (zoomSteps + 1)
	if ACTIONS.secondaryfire:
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

func view_roll(delta:float) -> void:
	return
