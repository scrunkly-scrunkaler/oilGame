extends Label

func update(moveState:String, stanceState:String, jumpState:String, zoomState:String) -> void:
	var states := PackedStringArray()
	for state in [moveState, stanceState, jumpState, zoomState]:
		if state != "NONE":
			states.append(state)
	text = "STATE: " + ", ".join(states)
	return
