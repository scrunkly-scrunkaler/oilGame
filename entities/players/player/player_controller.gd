extends RigidBody3D

#########################################################################################################################################
### ENGINE CALLBACKS ###
#########################################################################################################################################

func _ready() -> void:
	# connect script callbacks
	_signal_connector()
	# build out the player
	%core.player_assembly()
	return

func _unhandled_input(event:InputEvent) -> void:
	%mouselook.mouse_handler(event)
	return

func _physics_process(delta:float) -> void:
	# cam effects
	%cameffects.debug_tpp_transitioner(delta)
	%cameffects.zoom_cam_transitioner(delta)
	%cameffects.view_roll(delta)
	
	# movement
	%core.update_rays()
	%core.stance_cam_transitioner(delta)
	%core.state_manager(delta)
	%core.movement_handler(delta)
	return

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	%core.speed_limiter(state)
	return

#########################################################################################################################################
### SCRIPT CALLBACKS ###
#########################################################################################################################################

func _signal_connector() -> void:
	SIGNALS.player_on_movestate_transition.connect(%core.on_movestate_transition)
	SIGNALS.player_on_jumpstate_transition.connect(%core.on_jumpstate_transition)
	SIGNALS.player_on_stancestate_transition.connect(%core.on_stancestate_transition)
	return
