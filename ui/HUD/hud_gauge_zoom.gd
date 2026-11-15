extends Label

func update(zoomState: String, zoomFactor: float) -> void:
	if zoomState != "NONE":
		self.show()
		text = "ZOOM: " + str(zoomFactor) + "x"
	else:
		self.hide()
	return
