extends NetObject
class_name Collectible

@export var collector : int = -1;
@export var position : Vector3;
@export var enabled : bool = false;

@export_category("Non Networked")
@export var transform : Node3D;


var currentCollector : int;

func _process(delta: float) -> void:
	if(currentCollector != collector):
		currentCollector = collector;
		if(currentCollector != -1):
			CollectedVisuals();
		else:
			UncollectedVisuals();
			
func Enable():
	enabled = true;
	transform.visible = true;
	pass;
	
func Disable():
	enabled = false;
	transform.visible = false;
	pass;

func UncollectedVisuals():
	pass;

func CollectedVisuals():
	pass;

func UncollectedPhysics():
	collector = -1;
	pass;

func CollectedPhysics():
	pass;
