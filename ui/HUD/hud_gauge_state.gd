extends Label

func update(stateNames:PackedStringArray) -> void:
	var states := PackedStringArray()
	for state in stateNames:
		if state != "NONE":
			states.append(state)
	text = "STATE: " + ", ".join(states)
	return
