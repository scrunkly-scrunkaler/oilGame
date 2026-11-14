extends Label

func _process(_delta: float) -> void:
	var player = self.get_owner().get_parent()
	if player == null:
		return
	
	var states := PackedStringArray()
	if player.moveState != player.MOVEMENT_STATE.NONE:
		states.append(str(player.MOVEMENT_STATE.find_key(player.moveState)))
	if player.stanceState != player.STANCE_STATE.NONE:
		states.append(str(player.STANCE_STATE.find_key(player.stanceState)))
	if player.jumpState != player.JUMP_STATE.NONE:
		states.append(str(player.JUMP_STATE.find_key(player.jumpState)))
	if player.zoomState != player.ZOOM_STATE.NONE:
		states.append(str(player.ZOOM_STATE.find_key(player.zoomState)))
	self.text = "STATE: " + ", ".join(states)
