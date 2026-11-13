extends Node

var DEFAULT_SETTINGS:Dictionary = {}

#########################################################################################################################################
### ALL SETTINGS (except keybinds, which are generated separately) ###
#########################################################################################################################################

# ensure all settings have an @export tag and a corresponding @export_group.
@export_group("mouse")
@export var sensitivity:float = 2.5

@export_group("gameplay")
@export var player_fov:float = 74.0
@export var toggle_aim:bool = false
@export var toggle_crouch:bool = false
@export var toggle_sprint:bool = false
@export var toggle_walk:bool = false
@export var cycle_zoom:bool = false
@export var autojump:bool = false

#########################################################################################################################################
### ENGINE CALLBACKS ###
#########################################################################################################################################

func _ready() -> void:
	_get_defaults()
	load_preferences()
	return

### HELPER FUNCTIONS ###

func _get_defaults() -> void:
	var section:String = ""
	for property:Dictionary in get_script().get_script_property_list():
		# if the property is an export group, assign it as the active section until a new one shows up, and go to the next property.
		if property["usage"] & PROPERTY_USAGE_GROUP:
			section = property["name"]
			continue
		# if the property isn't an @export variable, skip it and go to the next property.
		if not (property["usage"] & PROPERTY_USAGE_EDITOR):
			continue
		if not DEFAULT_SETTINGS.has(section):
			DEFAULT_SETTINGS[section] = {}
		DEFAULT_SETTINGS[section][property["name"]] = get(property["name"])

#########################################################################################################################################
### SAVING & LOADING SETTINGS ###
#########################################################################################################################################

func load_preferences() -> void:
	# first, we set the game's defaults and write them to disk so the user has a reference file they can work off of in case they accidentally nuke their own.
	var defaultPreferences:ConfigFile = ConfigFile.new()
	for section:String in DEFAULT_SETTINGS:
		for key:String in DEFAULT_SETTINGS[section]:
			defaultPreferences.set_value(section, key, DEFAULT_SETTINGS[section][key])
	for action:StringName in InputMap.get_actions():
		# we have to encode the action's name before writing to memory because ConfigFile can't interpret actions containing whitespace.
		var encoded_action:String = String(action).uri_encode()
		defaultPreferences.set_value("keybinds", encoded_action, InputMap.action_get_events(action))
		defaultPreferences.set_value("deadzones", encoded_action, InputMap.action_get_deadzone(action))
	
	var defaultSaveResult:Error = defaultPreferences.save("user://preferences_default.cfg")
	if defaultSaveResult != OK:
		push_warning("Could not save preferences_default.cfg. Error: %s" % defaultSaveResult)
	
	# next, we load the player's preferences from disk (if there are any). If there aren't, we create those that are missing from default.
	var playerPreferences:ConfigFile = ConfigFile.new()
	var preferenceLoadResult:Error = playerPreferences.load("user://preferences.cfg")
	if preferenceLoadResult != OK:
		playerPreferences.clear()
		push_warning("Could not load preferences.cfg. Using defaults. This is normal if this is the game's first time starting up. Error: %s" % preferenceLoadResult)
		
	for section:String in defaultPreferences.get_sections():
		for key:String in defaultPreferences.get_section_keys(section):
			var defaultValue = defaultPreferences.get_value(section, key)
			if not playerPreferences.has_section_key(section, key):
				playerPreferences.set_value(section, key, defaultValue)
			else:
				var playerValue = playerPreferences.get_value(section, key)
				# since we're pulling this value from the .cfg file, we need to verify that the preference is actually valid and not some bullshit the user wrote in themselves.
				if not _preference_is_valid(section, playerValue, defaultValue):
					push_warning("The set value for %s is invalid! Replacing with default value..." % key)
					playerPreferences.set_value(section, key, defaultValue)
	
	var preferenceSaveResult:Error = playerPreferences.save("user://preferences.cfg")
	if preferenceSaveResult != OK:
		push_warning("Could not save preferences.cfg. Error: %s" % preferenceSaveResult)
	
	# now, we apply the loaded preferences to the game's live settings.
	for section:String in DEFAULT_SETTINGS:
		for key:String in DEFAULT_SETTINGS[section]:
			set(key, playerPreferences.get_value(section, key))
	
	for action:StringName in InputMap.get_actions():
		var encoded_action:String = String(action).uri_encode()
		InputMap.action_erase_events(action)
		for keybind in playerPreferences.get_value("keybinds", encoded_action):
			InputMap.action_add_event(action, keybind)
		InputMap.action_set_deadzone(action, playerPreferences.get_value("deadzones", encoded_action))
	return

func save_preferences() -> void:
	# super simple; take whatever's loaded in memory and save it to preferences.cfg.
	var playerPreferences:ConfigFile = ConfigFile.new()
	for section:String in DEFAULT_SETTINGS:
		for key:String in DEFAULT_SETTINGS[section]:
			playerPreferences.set_value(section, key, get(key))
	
	for action:StringName in InputMap.get_actions():
		var encoded_action:String = String(action).uri_encode()
		playerPreferences.set_value("keybinds", encoded_action, InputMap.action_get_events(action))
		playerPreferences.set_value("deadzones", encoded_action, InputMap.action_get_deadzone(action))
	
	var preferenceSaveResult:Error = playerPreferences.save("user://preferences.cfg")
	if preferenceSaveResult != OK:
		push_warning("Could not save preferences.cfg. Error: %s" % preferenceSaveResult)
	return

### HELPER FUNCTIONS ###

func _preference_is_valid(section:String, value, defaultValue) -> bool:
	# compare the player's set preference against it's default value. If the player's preference isn't valid (in any of the many ways this is possible), return false.
	match typeof(defaultValue):
		TYPE_BOOL:
			return value is bool
		TYPE_INT:
			return value is int
		TYPE_FLOAT:
			if not (value is float or value is int):
				return false
			if not is_finite(value):
				return false
			if section == "deadzones":
				return value >= 0.0 and value <= 1.0
			return true
		TYPE_ARRAY:
			if not (value is Array):
				return false
			if section == "keybinds":
				for keybind in value:
					if not (keybind is InputEvent):
						return false
					if not keybind.is_action_type():
						return false
			return true
	return false
