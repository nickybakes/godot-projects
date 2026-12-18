extends GameMechanic
class_name BattleRoyaleRing

@export var radius : float = 5.0;
@export var position : Vector2 = Vector2.ZERO;
@export var enabled : bool = true;

@export_category("Gameplay")
@export var mainRingTime : float = 60;
@export var outsideRingDamage : float = 1.0;
@export var outsideRingTrackerHeartbeat : float = .5;
@export var finalRingShrinkSpeed : float = 1.0;
@export var finalRingNoInteractionTime : float = 10;
@export var maxFinalRingTime : float = 60;

@export_category("Non Networked")
@export var ringVisual : RingOfFire;
@export var cameraTarget : CameraTarget;
@export var radiusToCameraTargetStrength : Curve;

var startRingRadius : float
var finalRingRadius : float;
var startRingPosition : Vector2;
var finalRingPosition : Vector2;
var isFinalRing : bool = false;

var finalRingTime : float;
var currentShrinkTime : float;

var timeSinceLastInteraction : float = 0.0;


func DoSpawnParams():
	super();
	if(Network.IsHost()):
		startRingRadius = GameSceneSetup.GSS.battleRoyaleRingStartRadius;
		radius = startRingRadius;
		currentShrinkTime = 0;
		var ringPoint = GameSceneSetup.GSS.GetRandomRingPoint();
		finalRingRadius = ringPoint.GetFinalRingRadius();
		startRingPosition = Vector2(GameSceneSetup.GSS.mapCenter.global_position.x, GameSceneSetup.GSS.mapCenter.global_position.z);
		position = startRingPosition;
		finalRingPosition = Vector2(ringPoint.global_position.x, ringPoint.global_position.z);

func _ready() -> void:
	if(GameManager.Manager.gameModeController is BattleRoyaleGMC):
		(GameManager.Manager.gameModeController as BattleRoyaleGMC).ring = self;

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	ringVisual.global_position = Vector3(position.x, 0, position.y);
	ringVisual.radius = radius;
	ringVisual.visible = enabled;
	if(!enabled):
		return;
		
	cameraTarget.goalStrength = radiusToCameraTargetStrength.sample(radius);
	
	if(GameManager.Manager.gameFinished):
		return;
		
	if(GameManager.Manager):
		for netBall : NetBall in GameManager.Manager.balls.values():
			var ballController : BallMCC = netBall.ballController;
			var dist = position.distance_to(Vector2(ballController.global_position.x, ballController.global_position.z));
			if(dist > radius):
				if(ballController.updatePhysics && ballController.invulnStat.value == 0):
					ballController.healthStat.Spend(outsideRingDamage * delta);
					
				if(ballController.updateVisuals):
					ballController.visuals.StartRingFireVisual();
					ballController.visuals.ballHubElement.trackerLine.goalHeartbeat = outsideRingTrackerHeartbeat;
				pass;
			else:
				if(ballController.updateVisuals):
					ballController.visuals.StopRingFireVisual();
					ballController.visuals.ballHubElement.trackerLine.goalHeartbeat = 0;
				pass;
	
	if(!isDummy):
		if(!isFinalRing):
			currentShrinkTime = move_toward(currentShrinkTime, mainRingTime, delta);
			var t = currentShrinkTime/mainRingTime;
			radius = lerp(startRingRadius, finalRingRadius, t);
			position = lerp(startRingPosition, finalRingPosition, t);
			if(currentShrinkTime >= mainRingTime):
				isFinalRing = true;
		elif(radius > 0.0):
			finalRingTime = move_toward(finalRingTime, maxFinalRingTime, delta);
			timeSinceLastInteraction += delta;
			if(timeSinceLastInteraction >= finalRingNoInteractionTime || finalRingTime >= maxFinalRingTime):
				radius = move_toward(radius, 0, finalRingShrinkSpeed * delta);
			pass;
		pass;
			
	pass


func OnInteraction():
	timeSinceLastInteraction = 0;
	pass;
