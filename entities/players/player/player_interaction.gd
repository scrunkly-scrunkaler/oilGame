extends Node
@export var player:RigidBody3D

### adjustables ###

var interactReach:float = 1.9			# (def: 1.9) the maximum distance from which the player can interact with an interactable (in meters)
var interactAssistCoef:float = 0.028	# (def: 0.028) the coeffiecient that dictates the size of the player's shapecast interaction assister

### intermediaries ###

#########################################################################################################################################

func try_interact() -> void:
	return
