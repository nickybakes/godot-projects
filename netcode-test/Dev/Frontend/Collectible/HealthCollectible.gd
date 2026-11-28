extends Collectible
class_name HealthCollectible

@export_category("Non Networked")
@export var animationPlayer : AnimationPlayer;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animationPlayer.play("idle");
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
