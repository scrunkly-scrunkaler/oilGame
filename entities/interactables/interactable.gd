extends Activatable
class_name Interactable
@export var targets: Array[Node]
@export var behavior:BEHAVIOR = BEHAVIOR.PRESS
@export var duration:float = 0.50
@export var timer:Timer
enum BEHAVIOR {PRESS,TOGGLE,HOLD}

func interact(is_press:bool = true) -> void:
	match behavior:
		BEHAVIOR.PRESS:
			if not is_press:
				return
			if timer.is_stopped():
				timer.start(duration)
				self.activate(self)
				_activate_targets()
				
		BEHAVIOR.TOGGLE:
			if not is_press:
				return
			if timer.is_stopped():
				timer.start(duration)
				if is_active:
					self.deactivate(self)
					_deactivate_targets()
				else:
					self.activate(self)
					_activate_targets()
					
		BEHAVIOR.HOLD:
			if is_press:
				self.activate(self)
				_activate_targets()
				
			else:
				self.deactivate(self)
				_deactivate_targets()
	return

### HELPER FUNCTIONS ###

func _on_timeout() -> void:
	match behavior:
		BEHAVIOR.PRESS:
			self.deactivate(self)
			_deactivate_targets()
		BEHAVIOR.TOGGLE:
			pass
		BEHAVIOR.HOLD:
			pass
	return

func _activate_targets() -> void:
	for target in targets:
		if target is Interactable:
			target.interact()
		elif target is Activatable:
			target.activate(self)
	return

func _deactivate_targets() -> void:
	for target in targets:
		if target is Interactable:
			target.interact(false)
		elif target is Activatable:
			target.deactivate(self)
	return
