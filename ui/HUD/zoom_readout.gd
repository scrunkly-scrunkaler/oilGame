extends Label

func _process(_delta: float) -> void:
	var player = self.get_owner().get_parent()
	if player == null:
		return
	
	if player.zoomState != player.ZOOM_STATE.NONE:
		self.show()
		self.text = "ZOOM: " + str(player.magnificationFactor) + "x"
	else:
		self.hide()
	return
