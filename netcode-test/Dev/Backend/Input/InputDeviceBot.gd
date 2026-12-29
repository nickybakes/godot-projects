extends InputDevice
class_name InputDeviceBot

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	name = "Bot Input";
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super(delta);
	pass
	
func GetMoveInput():
	pass;
