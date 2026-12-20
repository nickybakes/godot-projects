@icon("res://Editor/Icons/CameraAttributesPractical.svg")
extends Node3D
class_name CameraTarget


@export var goalStrength = 1.0;
@export var startingStrength = 1.0;
@export var maxStrength = 1.0;
@export var minStrength = 0.0;
@export var transitionSpeed : float = 1.0;
#@export var heightOffsetTransitionSpeed : float = 1.0;

#var currentHeightOffset : float = 0.0;
#var goalHeightOffset : float = 0.0;

var strength = 1.0;

func _ready() -> void:
	strength = startingStrength;
	CameraManager.CM.focuser.AddTarget(self);
	pass;

func GetStrength() -> float:
	return clamp(strength, minStrength, maxStrength);
	
func GetPosition() -> Vector3:
	var pos = global_position;
	#pos.y += currentHeightOffset;
	return pos;


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	strength = move_toward(strength, goalStrength, transitionSpeed * delta);
	#currentHeightOffset = move_toward(currentHeightOffset, goalHeightOffset, heightOffsetTransitionSpeed * delta);
	pass
