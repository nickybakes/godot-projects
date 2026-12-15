@tool
extends Node
class_name VFXCacheData

@export var vfx : PackedScene:
	set(value):
		if(value == null):
			vfx = null;
			return;
		var sceneState = value.get_state();
		var count = sceneState.get_node_count();
		if(count > 0):
			var propCount = sceneState.get_node_property_count(0);
			for i in propCount:
				if(sceneState.get_node_property_name(0, i) == 'script'):
					var script = sceneState.get_node_property_value(0, i) as Script;
					var type = script.get_global_name();
					if(type == 'VisualEffect'):
						vfx = value;
					else:
						printerr("Not of type VisualEffect");
					pass;
			
@export var cacheAmount : int = 8;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
