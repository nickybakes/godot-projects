extends Node3D
class_name CameraTester


var currStep = -1;

var steps : Array[Node3D];

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if(!OS.has_feature('editor')):
		queue_free();
	visible = false;
	steps = [];
	for child in get_children():
		if(child is Node3D):
			steps.push_back(child);
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(Input.is_action_just_pressed("cameraTestNext")):
		currStep += 1;
		if(currStep >= steps.size()):
			currStep = 0;
		ActivateCameraTest(currStep);
		pass;

func ActivateCameraTest(stepIndex : int):
	var parent = steps[stepIndex] as Node3D;
	var balls : Array[NetBall] = GameManager.Manager.balls.values();
	var index = 0;
	for child : Node3D in parent.get_children():
		if balls.size() > index:
			balls[index].ballController.global_position = child.global_position;
		index += 1;
