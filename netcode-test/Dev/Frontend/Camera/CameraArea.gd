extends Node3D
class_name CameraArea

@export var minHeightOffset : float = 0.0;
@export var heightOffsetTransitionTime : float = 1.0;

var currentHeightOffset : float = 0.0;

func _ready() -> void:
	#if(visible):
	CameraManager.CM.focuser.AddArea(self);
	visible = false;


func PointInsideArea(point : Vector3) -> bool:
	var min : Vector3 = global_position - (global_basis.get_scale() * .5);
	var max : Vector3 = global_position + (global_basis.get_scale() * .5);
	var inside = point.x >= min.x && point.x < max.x && point.y >= min.y && point.y < max.y && point.z >= min.z && point.z < max.z;
	#print(min, ", ", max, ", ", point, ", ", inside);
	return inside;

func UpdateHeightOffset(delta: float, inside: bool):
	var goal = 0;
	if(inside):
		goal = minHeightOffset;
	currentHeightOffset = move_toward(currentHeightOffset, goal, (minHeightOffset/ heightOffsetTransitionTime) * delta);
	pass;
