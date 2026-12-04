extends RigidBody3D

signal movestate_changed(oldState,newState)
signal entered_movestate_grounded(oldState)
signal entered_movestate_aerial(oldState)
signal entered_movestate_swimming(oldState)
signal entered_movestate_noclip(oldState)

signal jumpstate_changed(oldState,newState)
signal entered_jumpstate_none(oldState)
signal entered_jumpstate_jumping(oldState)
signal entered_jumpstate_landing(oldState)

signal targetstance_changed(oldState,newState)
signal entered_targetstance_none(oldState)
signal entered_targetstance_crouched(oldState)
signal entered_targetstance_lowcrouched(oldState)

signal stancestate_changed(oldState,newState)
signal entered_stancestate_none(oldState)
signal entered_stancestate_crouched(oldState)
signal entered_stancestate_lowcrouched(oldState)

signal mousestate_changed(oldState,newState)
signal entered_mousestate_look(oldState)
signal entered_mousestate_interact(oldState)

signal entered_zoom
signal exited_zoom
signal zoom_factor_changed(factor)

#########################################################################################################################################
### ENGINE CALLBACKS ###
#########################################################################################################################################

func _ready() -> void:
	# build out the player
	%core.player_assembly()
	return

func _unhandled_input(event:InputEvent) -> void:
	%mouselook.mouse_movement(event)
	return

func _process(delta:float) -> void:
	%cameffects.zoom_cam_transitioner(delta)
	%cameffects.view_roll(delta)
	%cameffects.manipulatable_cam_tracking(delta)
	%cameffects.debug_tpp_transitioner(delta)
	return

func _physics_process(delta:float) -> void:
	# movement
	%core.update_rays(delta)
	%core.stance_cam_transitioner(delta)
	%core.state_manager(delta)
	%core.movement_handler(delta)
	
	# interaction
	%interaction.try_interact()
	
	# mouselook stuff
	%mouselook.mouse_physics_handler()
	return

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	%core.get_rotated_idiot(state)
	%core.speed_limiter(state)
	return

func get_state_names() -> PackedStringArray:
	var core:Node = %core
	return PackedStringArray([
		core.MOVEMENT_STATE.find_key(core.moveState),
		core.STANCE_STATE.find_key(core.stanceState),
		core.JUMP_STATE.find_key(core.jumpState)
	])
