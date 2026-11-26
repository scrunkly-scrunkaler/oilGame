extends Node
## Run with Godot --headless --path . tests/test_button_subclass.tscn

const ButtonScript = preload("res://entities/interactables & activatables/templates & frameworks/frameworks/button.gd")

var checks:int = 0
var failures:int = 0

func _ready() -> void:
	_run.call_deferred()
	return

func _check(condition:bool,message:String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)
	return

func _run() -> void:
	var interactable:Interactable = Interactable.new()
	add_child(interactable)
	interactable.set_value(0.4)
	var events:Dictionary = {"initiated":0,"updated":0,"terminated":0}
	interactable.interaction_initiated.connect(func(_player,_point): events.initiated += 1)
	interactable.interaction_updated.connect(func(_delta): events.updated += 1)
	interactable.interaction_terminated.connect(func(): events.terminated += 1)
	interactable.update_interaction(Vector2.ONE)
	interactable.terminate_interaction()
	interactable.initiate_interaction(null,Vector3.ZERO)
	interactable.initiate_interaction(null,Vector3.ZERO)
	interactable.update_interaction(Vector2.ONE)
	interactable.terminate_interaction()
	interactable.terminate_interaction()
	_check(events.initiated == 1 and events.updated == 1 and events.terminated == 1,"Shared session guards and signals run exactly once")
	_check(not interactable.state and interactable.value == 0.4,"Shared interaction functions do not change state or value")
	_check(interactable.get_child_count() == 0,"Shared Interactable has no button timer")

	for inverted in [false,true]:
		for mode in ButtonScript.BEHAVIOR.values():
			var button = ButtonScript.new()
			button.behavior = mode
			button.duration = 0.01
			button.inverted = inverted
			button.min_value = -2.0
			button.max_value = 3.0
			add_child(button)
			var label:String = "mode %d, inverted %s" % [mode,inverted]
			_check(button is Interactable,"Button retains the shared interaction type: " + label)
			_check(button.state == inverted and button.value == (3.0 if inverted else -2.0),"Button initializes its resting state and output: " + label)
			button.initiate_interaction(null,Vector3.ZERO)
			_check(button.interacting and button.state == not inverted,"First interaction applies button behavior: " + label)
			_check(button.value == (-2.0 if inverted else 3.0),"Button uses the configured output range: " + label)
			button.initiate_interaction(null,Vector3.ZERO)
			_check(button.state == not inverted,"Repeated initiation during a session is ignored: " + label)
			button.terminate_interaction()
			_check(not button.interacting,"Button termination ends the shared session: " + label)
			_check(button.state == not inverted,"Early release preserves the pulse, latch, or minimum hold: " + label)
			await get_tree().create_timer(0.05).timeout
			var expected_state:bool = not inverted if mode == ButtonScript.BEHAVIOR.TOGGLE else inverted
			_check(button.state == expected_state,"Timer respects the selected button mode: " + label)
			if mode == ButtonScript.BEHAVIOR.TOGGLE:
				button.initiate_interaction(null,Vector3.ZERO)
				button.terminate_interaction()
				_check(button.state == inverted,"Second accepted toggle returns to the initial state: " + label)
			button.queue_free()
			await get_tree().process_frame

	# A source button commands a target button through its interaction functions.
	var source = ButtonScript.new()
	source.behavior = ButtonScript.BEHAVIOR.HOLD
	source.duration = 0.01
	source.max_value = 20.0
	add_child(source)
	var target = ButtonScript.new()
	target.behavior = ButtonScript.BEHAVIOR.TOGGLE
	target.duration = 0.01
	target.max_value = 7.0
	add_child(target)
	var receiver:Activatable = Activatable.new()
	add_child(receiver)
	source.targets.assign([target,receiver])
	source.initiate_interaction(null,Vector3.ZERO)
	await get_tree().create_timer(0.05).timeout
	_check(target.interacting and target.state and target.value == 7.0,"Remote press runs the target's own mode and output mapping")
	_check(receiver.state and receiver.value == 20.0,"Plain Activatable receives the source's state and value")
	source.terminate_interaction()
	await get_tree().process_frame
	_check(not target.interacting and target.state,"Remote release ends a TOGGLE session without turning it off")
	source.initiate_interaction(null,Vector3.ZERO)
	await get_tree().process_frame
	_check(not target.state and target.value == target.min_value,"Next remote press toggles the receiving button off")
	source.terminate_interaction()
	await get_tree().process_frame

	for scene_path in [
		"res://entities/interactables & activatables/interactables/dev/button/button.tscn",
		"res://entities/interactables & activatables/interactables/dev/small_button/small_button.tscn",
	]:
		var instance:Node = load(scene_path).instantiate()
		add_child(instance)
		_check(instance.get_script() == ButtonScript,"Existing button scene uses the subclass: " + scene_path)
		instance.queue_free()
		await get_tree().process_frame

	print("Button subclass: %d checks, %d failures" % [checks,failures])
	get_tree().quit(1 if failures else 0)
	return
