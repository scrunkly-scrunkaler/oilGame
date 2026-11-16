extends CanvasLayer
@export var player:RigidBody3D

#########################################################################################################################################
### ENGINE CALLBACKS ###
#########################################################################################################################################

func _ready() -> void:
	if is_instance_valid(player):
		player.movestate_changed.connect(_on_state_changed)
		player.stancestate_changed.connect(_on_state_changed)
		player.jumpstate_changed.connect(_on_state_changed)
		player.entered_zoom.connect(%zoomGauge.show)
		player.exited_zoom.connect(%zoomGauge.hide)
		player.zoom_factor_changed.connect(%zoomGauge.update)
		%stateGauge.update(player.get_state_names())
	return

func _on_state_changed(_oldState:int, _newState:int) -> void:
	%stateGauge.update(player.get_state_names())
	return
