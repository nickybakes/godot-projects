extends Collectible
class_name HealthCollectible

@export_category("Gameplay")
@export var healAmount : float = 3.0;

@export_category("Non Networked")
@export var animationPlayer : AnimationPlayer;
@export var animationTree : AnimationTree;
@export var particles : GPUParticles3D;
@export var goToCollectorTime : float = .75;
@export var goToCollectorMovement : Curve;

var animationStateMachine : AnimationNodeStateMachinePlayback;
var inCollectionMovement : bool = false;
var timeSinceCollection : float = 0;
var collectorController : BallMCC;


func DoSpawnParams():
	super();
	GetAnimationStateMachine();

func GetAnimationStateMachine():
	animationStateMachine = animationTree.get("parameters/playback") as AnimationNodeStateMachinePlayback;

func Enable():
	super();
	animationStateMachine.start("spawn", true);
	inCollectionMovement = false;
	particles.emitting = true;
	
func CollectedVisuals():
	timeSinceCollection = 0;
	inCollectionMovement = true;
	collectorController = GameManager.Manager.balls[collector].ballController;
	animationStateMachine.start("collect", true);
	
func _process(delta: float) -> void:
	super(delta);
	
	if(inCollectionMovement && collectorController):
		timeSinceCollection += delta;
		var t : float = timeSinceCollection/goToCollectorTime;
		transform.global_position = lerp(position, collectorController.global_position, goToCollectorMovement.sample(t))
		
		if(timeSinceCollection >= goToCollectorTime):
			inCollectionMovement = false;
			if(!isDummy):
				Disable();
		pass;
	else:
		transform.global_position = position;
	pass;

func OnCollectMovementFinished():
	if(collectorController && collectorController.updatePhysics):
		collectorController.healthStat.Spend(-healAmount);
	pass;

func Disable():
	super();
	if(collectorController):
		OnCollectMovementFinished();
		collectorController = null;
		particles.emitting = false;
		particles.restart();
		if(!isDummy):
			GameManager.Manager.collectibleManager.CollectibleCollected(self);

func PossibleCollector(ball : BallMCC):
	if(CanBeCollected() && locallyCollectible):
		locallyCollectible = false;
		SendCollectionInteraction(ball);
		
	pass;
