@tool
extends Activatable
class_name Interactable

signal interacted(is_press:bool,player:Node,interact_point:Vector3)

@export var targets:Array[Node]
@export var duration:float = 0.10
@export var behavior:BEHAVIOR = BEHAVIOR.PRESS:
	set(value):
		behavior = value
		if behavior in [BEHAVIOR.PRESS, BEHAVIOR.TOGGLE]:
			grabs_mouse = false
@export var grabs_mouse:bool = false:
	set(value):
		grabs_mouse = value
		if grabs_mouse:
			behavior = BEHAVIOR.HOLD
enum BEHAVIOR {PRESS,TOGGLE,HOLD}

var timer:Timer
var who_is_responsible:Node = null
var interaction_point:Vector3 = Vector3.ZERO

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	super._ready()
	if timer == null:
		timer = Timer.new()
		timer.name = "InteractionTimer"
		add_child(timer)
	timer.one_shot = true
	if not timer.timeout.is_connected(_on_timeout):
		timer.timeout.connect(_on_timeout)
	interacted.connect(_onInteract)
	return

func _onInteract(is_press:bool,player:Node,interact_point:Vector3) -> void:
	match behavior:
		BEHAVIOR.PRESS:
			if not is_press:
				return
			if timer.is_stopped():
				timer.start(duration)
				who_is_responsible = player
				interaction_point = interact_point
				self.activated.emit(who_is_responsible,self,interact_point)
				_activate_targets()
				
		BEHAVIOR.TOGGLE:
			if not is_press:
				return
			if timer.is_stopped():
				timer.start(duration)
				who_is_responsible = player
				interaction_point = interact_point
				if is_active:
					self.deactivated.emit(who_is_responsible,self,interaction_point)
					_deactivate_targets()
				else:
					self.activated.emit(who_is_responsible,self,interaction_point)
					_activate_targets()
					
		BEHAVIOR.HOLD:
			if is_press:
				who_is_responsible = player
				interaction_point = interact_point
				self.activated.emit(who_is_responsible,self,interaction_point)
				_activate_targets()
				
			else:
				self.deactivated.emit(who_is_responsible,self,interaction_point)
				_deactivate_targets()
	return

### HELPER FUNCTIONS ###

func _on_timeout() -> void:
	match behavior:
		BEHAVIOR.PRESS:
			self.deactivated.emit(who_is_responsible,self,interaction_point)
			_deactivate_targets()
		BEHAVIOR.TOGGLE:
			pass
		BEHAVIOR.HOLD:
			pass
	return

func _on_mouse_moved() -> void:
	return

func _activate_targets() -> void:
	for target in targets:
		if target is Interactable:
			target.interacted.emit(true,who_is_responsible,interaction_point)
		elif target is Activatable:
			target.activated.emit(who_is_responsible,self,interaction_point)
	return

func _deactivate_targets() -> void:
	for target in targets:
		if target is Interactable:
			target.interacted.emit(false,who_is_responsible,interaction_point)
		elif target is Activatable:
			target.deactivated.emit(who_is_responsible,self,interaction_point)
	return
