extends Node3D
class_name CameraArea

enum Shape{
	Box,
	#Sphere
}

@export var shape : Shape = Shape.Box;

@export var minHeightOffset : float = 0.0;
#@export var heightOffsetTransitionTime : float = 1.0;

#var currentHeightOffset : float = 0.0;

func _ready() -> void:
	#if(visible):
	CameraManager.CM.focuser.AddArea(self);
	visible = false;


func PointInsideArea(point : Vector3) -> bool:
	var inside = false;
	match(shape):
		Shape.Box:
			var min : Vector3 = global_position - (global_basis.get_scale() * .5);
			var max : Vector3 = global_position + (global_basis.get_scale() * .5);
			inside = point.x >= min.x && point.x < max.x && point.y >= min.y && point.y < max.y && point.z >= min.z && point.z < max.z;
		#Shape.Sphere:
			#var direction = abs(global_position.direction_to(point));
			#var dist = abs(point - global_position);
			#var size = global_basis.get_scale() * .5 * direction;
			#inside = dist.x <= size.x && dist.y <= size.y && dist.z <= size.z;
			#print(dist, ", ", size, ", ", inside);
			
	#print(min, ", ", max, ", ", point, ", ", inside);
	return inside;

#func UpdateHeightOffset(delta: float, inside: bool):
	#var goal = 0;
	#if(inside):
		#goal = minHeightOffset;
	#currentHeightOffset = move_toward(currentHeightOffset, goal, (minHeightOffset/ heightOffsetTransitionTime) * delta);
	#pass;
