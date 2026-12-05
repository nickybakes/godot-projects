extends NetObject
class_name Collectible

@export var collector : int = -1;
@export var position : Vector3 = Vector3(0, -99999, 0);
@export var enabled : bool = false;

@export_category("Non Networked")
@export var transform : Node3D;
@export var minTimeEnabledBeforeCollectable : float = .75;
@export var cooldownTime : float = 7.5;

var locallyCollectible : bool = true;


var currentCollector : int;
var currentEnabled : bool;
var spawnPoint : CollectibleSpawnPoint;
var timeEnabled : float;
var timeDisabled : float;


func DoSpawnParams():
	if(spawnParams.has("enabled") && spawnParams["enabled"]):
		Enable();
	else:
		Disable();
		
	if(spawnParams.has("position")):
		position = spawnParams["position"];
		transform.position = position;

func _ready() -> void:
	if(GameManager.Manager):
		GameManager.Manager.collectibleManager.AddNewCollectible(self);

func SendCollectionInteraction(collectorBall : BallMCC):
	InteractionManager.Manager.SendInteraction(InteractionCreator.NewCollectAttempt(collectorBall, self));

func PossibleCollector(ball : BallMCC):
	pass;

func CanBeCollected() -> bool:
	return enabled && timeEnabled > minTimeEnabledBeforeCollectable && collector == -1;

func _process(delta: float) -> void:
	if(currentCollector != collector):
		currentCollector = collector;
		if(currentCollector != -1):
			CollectedVisuals();
		else:
			UncollectedVisuals();
			
	if(currentEnabled != enabled):
		currentEnabled = enabled;
		if(currentEnabled):
			Enable();
		else:
			Disable();
			
	if(enabled):
		timeEnabled += delta;
	else:
		timeDisabled += delta;
			
func Enable():
	if(!isDummy):
		enabled = true;
	transform.visible = true;
	locallyCollectible = true;
	timeEnabled = 0.0;
	pass;
	
func Disable():
	if(!isDummy):
		enabled = false;
	transform.visible = false;
	locallyCollectible = false;
	timeDisabled = 0.0;
	pass;

func UncollectedVisuals():
	pass;

func CollectedVisuals():
	pass;

func UncollectedPhysics():
	if(!isDummy):
		collector = -1;
	pass;

func CollectedPhysics(collectorNum : int):
	if(!isDummy):
		collector = collectorNum;
		spawnPoint.occupied = false;
	pass;
