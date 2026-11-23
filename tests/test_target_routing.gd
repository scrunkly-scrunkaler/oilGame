extends Node
## Run with Godot --headless --path . tests/test_target_routing.tscn

class Probe extends Node:
	signal activated(player:Node,source:Interactable,point:Vector3)
	signal deactivated(player:Node,source:Interactable,point:Vector3)
	signal while_held(player:Node,source:Interactable,point:Vector3,delta:Vector2)
	signal analog_value_changed(source:Interactable,value:Variant)
	var activations:int = 0
	var deactivations:int = 0
	var held_events:int = 0
	var analog_events:int = 0
	var last_player:Node
	var last_source:Interactable
	var last_point:Vector3
	var last_value:Variant

	func _init() -> void:
		activated.connect(func(player,source,point):
			activations += 1
			last_player = player
			last_source = source
			last_point = point)
		deactivated.connect(func(_player,_source,_point): deactivations += 1)
		while_held.connect(func(_player,_source,_point,_delta): held_events += 1)
		analog_value_changed.connect(func(source,value):
			analog_events += 1
			last_source = source
			last_value = value)

class LockProbe extends Manipulatable:
	var held_events:int = 0
	func _ready() -> void:
		analog_value_changed.connect(_onAnalogChange)
	func _physics_process(_delta:float) -> void:
		pass
	func _whileHeld(_player:Node,_source:Interactable,_point:Vector3,_delta:Vector2) -> void:
		held_events += 1

class RoutingButton extends Interactable:
	# Test interaction routing independently of deferred startup broadcasts.
	func _initialize_state() -> void:
		pass

var failures:int = 0
var checks:int = 0
@onready var root:Window = get_tree().root

func _ready() -> void:
	_run.call_deferred()

func _check(condition:bool,message:String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func _button(mode:Interactable.BEHAVIOR) -> Interactable:
	var button := RoutingButton.new()
	button.behavior = mode
	root.add_child(button)
	return button

func _run() -> void:
	var player := Node.new()
	root.add_child(player)
	var point := Vector3(1,2,3)
	var behavior := Probe.new()
	root.add_child(behavior)
	var receiver := Activatable.new()
	receiver.targets = [behavior]
	root.add_child(receiver)
	var button := _button(Interactable.BEHAVIOR.HOLD)
	var own_behavior := Probe.new()
	root.add_child(own_behavior)
	button.targets = [own_behavior,receiver]
	button.interacted.emit(true,player,point)
	_check(button.is_active and receiver.is_active,"HOLD activates its Activatable target")
	_check(own_behavior.activations == 1 and behavior.activations == 1,"Mixed targets activate exactly once")
	_check(behavior.last_player == player and behavior.last_source == button and behavior.last_point == point,"Routing preserves event context")
	_check(own_behavior.analog_events == 1 and behavior.analog_events == 1 and behavior.last_value == 1.0,"Analog output forwards exactly once through the chain")
	button.while_held.emit(player,button,point,Vector2.ONE)
	_check(own_behavior.held_events == 1 and behavior.held_events == 1,"Held events reach behavior and Activatable targets once")
	button.interacted.emit(false,player,point)
	_check(not button.is_active and not receiver.is_active,"HOLD release deactivates its target")
	_check(own_behavior.deactivations == 1 and behavior.deactivations == 1,"Mixed targets deactivate exactly once")
	_check(behavior.analog_events == 2 and behavior.last_value == 0.0,"Release emits the off output once")
	button.analog_output = 0.0
	_check(behavior.analog_events == 2,"Unchanged analog output does not emit again")

	var relay := Activatable.new()
	relay.targets = [button]
	root.add_child(relay)
	relay.activated.emit(player,button,point)
	_check(button.is_active and behavior.activations == 2,"Plain Activatable can remotely interact with a button and its targets")
	relay.deactivated.emit(player,button,point)
	_check(not button.is_active and behavior.deactivations == 2,"Remote release propagates through a button")

	var press := _button(Interactable.BEHAVIOR.PRESS)
	var press_behavior := Probe.new()
	root.add_child(press_behavior)
	press.targets = [press_behavior]
	press.duration = 0.01
	press.interacted.emit(true,player,point)
	await get_tree().create_timer(0.1).timeout
	_check(not press.is_active and press_behavior.activations == 1 and press_behavior.deactivations == 1,"PRESS timer deactivates its targets exactly once")

	var toggle := _button(Interactable.BEHAVIOR.TOGGLE)
	var toggle_behavior := Probe.new()
	root.add_child(toggle_behavior)
	toggle.targets = [toggle_behavior]
	relay.targets = [toggle]
	relay.activated.emit(player,button,point)
	relay.deactivated.emit(player,button,point)
	_check(toggle.is_active and toggle_behavior.deactivations == 0,"Remote release respects TOGGLE behavior")
	toggle.timer.stop()
	relay.activated.emit(player,button,point)
	_check(not toggle.is_active and toggle_behavior.activations == 1 and toggle_behavior.deactivations == 1,"Next remote press toggles off")

	var lock_target := LockProbe.new()
	root.add_child(lock_target)
	lock_target.while_held.connect(lock_target._whileHeld)
	relay.targets = [lock_target]
	relay.activated.emit(player,button,point)
	_check(lock_target.locked and not lock_target.is_active,"Manipulatable targets lock without starting a player grab")
	relay.while_held.emit(player,button,point,Vector2.ONE)
	_check(lock_target.held_events == 0,"Lock targets do not receive player dragging")
	relay.deactivated.emit(player,button,point)
	_check(not lock_target.locked,"Manipulatable targets unlock on deactivation")

	var mute_button := _button(Interactable.BEHAVIOR.HOLD)
	mute_button.outputs_analog_signal = false
	var mute_behavior := Probe.new()
	root.add_child(mute_behavior)
	var direct_listener := Probe.new()
	root.add_child(direct_listener)
	mute_button.analog_value_changed.connect(func(source,value):
		direct_listener.analog_value_changed.emit(source,value))
	lock_target.snapping = true
	lock_target.motionType = Manipulatable.MOTION_TYPE.LINEAR
	mute_button.targets = [mute_behavior,lock_target]
	mute_button.interacted.emit(true,player,point)
	_check(mute_button.analog_output == 1.0,"Disabled analog transmission still updates the internal output")
	_check(mute_behavior.activations == 1 and lock_target.locked,"Disabled analog transmission preserves activation and locking")
	_check(mute_behavior.analog_events == 0 and direct_listener.analog_events == 0 and lock_target.follow_position == null,"Disabled analog transmission sends no event or following command")
	mute_button.interacted.emit(false,player,point)
	_check(mute_button.analog_output == 0.0 and not lock_target.locked and mute_behavior.deactivations == 1,"Disabled analog transmission preserves release and unlocking")
	var startup_button := Interactable.new()
	startup_button.outputs_analog_signal = false
	startup_button.targets = [mute_behavior]
	root.add_child(startup_button)
	startup_button._initialize_state()
	_check(startup_button.analog_output == 0.0 and mute_behavior.analog_events == 0,"Startup initializes the internal output without transmitting when disabled")
	lock_target.locked = true
	mute_button.outputs_analog_signal = true
	mute_button.analog_output = 0.75
	_check(mute_behavior.analog_events == 1 and direct_listener.analog_events == 1 and lock_target.follow_position == 0.75,"Enabled sender commands a locked follower without a receiver opt-in")
	lock_target.outputs_analog_signal = false
	mute_button.analog_output = 0.25
	_check(lock_target.follow_position == 0.25 and lock_target._is_following(),"Follower's output toggle does not disable incoming commands")
	lock_target._onAnalogChange(lock_target,0.9)
	_check(lock_target.follow_position == 0.25,"Follower still ignores its own analog signal as a command")

	var unsupported := Node.new()
	root.add_child(unsupported)
	relay.targets = [null,unsupported,relay,behavior]
	var previous_activations := behavior.activations
	relay.activated.emit(player,button,point)
	relay.deactivated.emit(player,button,point)
	relay.while_held.emit(player,button,point,Vector2.ZERO)
	relay.analog_value_changed.emit(button,Vector2(-0.5,0.5))
	_check(behavior.activations == previous_activations + 1 and behavior.last_value == Vector2(-0.5,0.5),"Null, unsupported, and self targets are skipped; Vector2 analog input passes through")

	# Also check the migrated exports when running inside the full project.
	for scene_path in [
		"res://entities/interactables & activatables/interactables/dev/button/button.tscn",
		"res://entities/interactables & activatables/interactables/dev/small_button/small_button.tscn",
		"res://entities/interactables & activatables/activatables/dev/binary/monitor/monitor.tscn",
		"res://entities/interactables & activatables/activatables/dev/analog/text_display/text_display.tscn",
	]:
		if not ResourceLoader.exists(scene_path):
			continue
		var instance:Activatable = load(scene_path).instantiate()
		_check(instance.targets.size() == 1 and instance.targets[0] == instance.get_node("behavior"),"Migrated scene retains its behavior target: " + scene_path)
		instance.free()

	print("Target routing: %d checks, %d failures" % [checks,failures])
	get_tree().quit(1 if failures else 0)
