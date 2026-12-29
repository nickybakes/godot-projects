extends Control
class_name Hub

@export var hubElementPrefab : HubElement;
@export var hubProfile : HubProfile;



var elements : Dictionary[int, HubElement];

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	elements = {};
	pass # Replace with function body.
	
func AddElement(newElement : HubElement):
	self.add_child(newElement);
	newElement.visible = true;
	elements.set(newElement.id, newElement);
	ReorderElements();
	
func SpawnElement(id : int, params := {}) -> HubElement:
	var newElement : HubElement = hubElementPrefab.duplicate();
	self.add_child(newElement);
	newElement.visible = true;
	newElement.Setup(id, self, params);
	elements.set(id, newElement);
	ReorderElements();
	return newElement;

func RemoveElement(id : int):
	var hubElement = elements[id];
	elements.erase(id);
	hubElement.queue_free();
	ReorderElements();
	pass;

func ReorderElements():
	var size : int = 0;
	
	for element : HubElement in elements.values():
		if(element.visible):
			move_child(element, min(get_child_count(), element.id - 1));
			size += 1;
		
	add_theme_constant_override("separation", hubProfile.GetSeparationAmount(size));
	pass;
