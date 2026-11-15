extends CanvasLayer
@export var core:Node
@export var mouselook:Node
@export var cameffects:Node
@export var interaction:Node

#########################################################################################################################################
### ENGINE CALLBACKS ###
#########################################################################################################################################

func _process(_delta: float) -> void:
	# pull over the vars we need from the player
	var moveState: String = core.MOVEMENT_STATE.find_key(core.moveState)
	var stanceState: String = core.STANCE_STATE.find_key(core.stanceState)
	var jumpState: String = core.JUMP_STATE.find_key(core.jumpState)
	var zoomState: String = cameffects.ZOOM_STATE.find_key(cameffects.zoomState)
	var zoomFactor: float = cameffects.zoomFactor
	
	# update each element using the vars we pulled over
	%zoomGauge.update(zoomState, zoomFactor)
	%stateGauge.update(moveState, stanceState, jumpState, zoomState)
	return
