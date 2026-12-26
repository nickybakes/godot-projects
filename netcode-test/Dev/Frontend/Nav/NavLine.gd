@tool
extends NavPoint
class_name NavLine

@export var startPos : Vector3 = Vector3(0, 0, 2):
	set(value):
		startPos = value;
		start.position = startPos;
		
@export var endPos : Vector3 = Vector3(0, 0, -2):
	set(value):
		endPos = value;
		end.position = endPos;

@export_group("Internal")
@export var start : Node3D;
@export var end : Node3D;
@export var arrow : Node3D;

var currentStartPos := Vector3.ZERO;
var currentEndPos := Vector3.ZERO;

const HALF_ANGLE = PI * .5;

var currentScale := Vector3.ONE;


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(currentStartPos != start.global_position || currentEndPos != end.global_position || scale != currentScale):
		Refresh();
	pass

func GetCenter() -> Vector3:
	return currentStartPos.lerp(currentEndPos, .5);

func Refresh():
	#RedrawTransitions();
	currentStartPos = start.global_position;
	currentEndPos = end.global_position;
	currentScale = scale;
	RedrawTransitions();
	var midPoint = currentStartPos.lerp(currentEndPos, .5);
	var normal = (currentEndPos - currentStartPos).cross(Vector3.UP);
	normal.y = 0;
	normal = normal.normalized();
	var targetRotation = atan2(-normal.x, -normal.z);
	
	start.global_basis = start.global_basis.from_scale(Vector3.ONE);
	end.global_basis = end.global_basis.from_scale(Vector3.ONE);
	
	
	arrow.global_basis = arrow.global_basis.from_scale(Vector3.ONE);
	arrow.global_position = currentStartPos.lerp(currentEndPos, .5);
	arrow.global_rotation.y = HALF_ANGLE + targetRotation;
