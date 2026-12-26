@tool
extends Node3D
class_name ShadowDecal

func enter(area : Area3D):
	print("ENTER");
	
func exit(area : Area3D):
	print("EXIT");

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
