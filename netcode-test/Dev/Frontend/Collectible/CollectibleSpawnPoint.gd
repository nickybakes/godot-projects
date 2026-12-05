extends Node3D
class_name CollectibleSpawnPoint

@export var cooldown : float = 5.0;

var occupied : bool = false;
var cooldownTimer : float = 999999;
var onCooldown : bool = false;


func SetVacant():
	onCooldown = true;
	occupied = false;
	cooldownTimer = 0;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false;
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(onCooldown):
		cooldownTimer += delta;
		if(cooldownTimer >= cooldown):
			onCooldown = false;
			occupied = false
			GameSceneSetup.GSS.availableCollectibleSpawnPoints.push_back(self);
			
