@tool
extends Activatable
class_name Interactable
## "Interactables" are Activatables that can be directly interacted with. Interactables can activate Activatables.
## They can also target other Interactables, so you can have a button that toggles the state of another button, or something.

signal interacted(is_press:bool,player:Node,interact_point:Vector3)

@export var behavior:BEHAVIOR = BEHAVIOR.PRESS:
	set(value):
		behavior = value
		if behavior in [BEHAVIOR.PRESS, BEHAVIOR.TOGGLE]:
			grabs_mouse = false
@export var duration:float = 0.10
@export var inverted:bool = false:
	set(value):
		if self is not Manipulatable:
			inverted = value
@export var grabs_mouse:bool = false:
	set(value):
		grabs_mouse = value
		if grabs_mouse:
			behavior = BEHAVIOR.HOLD
@export_group("Analog")
@export_range(0,1,0.01) var analog_off:float = 0.00
@export_range(0,1,0.01) var analog_on:float = 1.00

enum BEHAVIOR {PRESS,TOGGLE,HOLD}

var timer:Timer
var who_is_responsible:Node = null
var interaction_point:Vector3 = Vector3.ZERO
var analog_output:Variant:
	set(value):
		if analog_output != value:
			analog_output = value
			analog_value_changed.emit(self,value)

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
				if not inverted:
					self.activated.emit(who_is_responsible,self,interact_point)
				else:
					self.deactivated.emit(who_is_responsible,self,interact_point)
				
		BEHAVIOR.TOGGLE:
			if not is_press:
				return
			if timer.is_stopped():
				timer.start(duration)
				who_is_responsible = player
				interaction_point = interact_point
				if is_active:
					self.deactivated.emit(who_is_responsible,self,interaction_point)
				else:
					self.activated.emit(who_is_responsible,self,interaction_point)
					
		BEHAVIOR.HOLD:
			if is_press:
				who_is_responsible = player
				interaction_point = interact_point
				if not inverted:
					self.activated.emit(who_is_responsible,self,interaction_point)
				else:
					self.deactivated.emit(who_is_responsible,self,interaction_point)
			else:
				if not inverted:
					self.deactivated.emit(who_is_responsible,self,interaction_point)
				else:
					self.activated.emit(who_is_responsible,self,interaction_point)
	return

func _onActivate(player:Node,source:Interactable,interact_point:Vector3) -> void: # overwriting from Activatable to include analog support
	super._onActivate(player,source,interact_point)
	_update_analog_output()
	return

func _onDeactivate(player:Node,source:Interactable,interact_point:Vector3) -> void: # overwriting from Activatable to include analog support
	super._onDeactivate(player,source,interact_point)
	_update_analog_output()
	return

func _initialize_state() -> void: # overwriting from Activatable to respect inversion state
	if inverted:
		activated.emit(null, self, global_position)
	else:
		deactivated.emit(null, self, global_position)
	return

### HELPER FUNCTIONS ###

func _on_timeout() -> void:
	match behavior:
		BEHAVIOR.PRESS:
			if not inverted:
				self.deactivated.emit(who_is_responsible,self,interaction_point)
			else:
				self.activated.emit(who_is_responsible,self,interaction_point)
		BEHAVIOR.TOGGLE:
			pass
		BEHAVIOR.HOLD:
			pass
	return

func _update_analog_output() -> void:
	analog_output = analog_on if is_active else analog_off
	return
