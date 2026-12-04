extends Interactable
class_name Multistage
## "Multistages" are simple interactables that advance a stage when you interact with them.
## Each stage represents an analog value output, ranging from min_value to max_value, spaced evenly throughout the range.
## These are effectively the non-physics-based version of Manipulatables. Useful for small dials and levers where full
## physical interaction doesn't make sense, but you still need an analog output.

@export var stages:int = 3			# How many stages total does this Multistage have?
@export var cooldown:float = 0.15	# How often can you interact with this Multistage?

var timer:Timer = Timer.new()
var current_stage:int = 0

#########################################################################################################################################

func _ready() -> void:
	add_child(timer)
	timer.one_shot = true
	_update_output_value()
	return

#########################################################################################################################################

func initiate_interaction(player:Node,point:Vector3) -> void:
	if not interacting:
		super.initiate_interaction(player,point)
		if timer.is_stopped():
			if cooldown > 0:
				timer.start(cooldown)
			current_stage = (current_stage + 1) % max(stages,1)
			_update_output_value()
	return

#########################################################################################################################################

func _update_output_value() -> void:
	var fraction:float = float(current_stage) / max(stages - 1,1)
	set_value(lerpf(min_value,max_value,1 - fraction if inverted else fraction))
	return
