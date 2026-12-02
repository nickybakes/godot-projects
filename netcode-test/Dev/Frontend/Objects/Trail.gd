extends Line2D
class_name Trail


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	add_point(global_position);
	pass
