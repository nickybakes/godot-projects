extends EliminationGMC
class_name LivesGMC

@export var suddenDeathRingUID : String;
@export var maxLivesForSuddenDeath : int = 5;
@export var baseSuddenDeathTime : int = 90;
@export var suddenDeathTimeMinLives : int = 0;
@export var suddenDeathTimePerLife : int = 20;
@export var suddenDeathWarningTime : float = 15;
@export var suddenDeathAnimator : AnimationPlayer;

@export var suddenDeathHealthRespawnMultiplier : float = 2.0;


var suddenDeathMaxTime : float = 100;
var suddenDeathTime : float = 0;
var countingDownSuddenDeath : bool;
var isSuddenDeath : bool;
var suddenDeathWarningShown : bool;


func _ready() -> void:
	if(LobbyManager.Lobby):
		SetGameModeRules();
		if(Network.IsHost()):
			GameNetManager.GameNet.netObjectManager.SpawnNetObject(suddenDeathRingUID, {}, true);
			var suddenDeathLives = min(GameManager.Manager.numLives, maxLivesForSuddenDeath);
			suddenDeathLives = max(suddenDeathLives - suddenDeathTimeMinLives, 0);
			suddenDeathMaxTime = baseSuddenDeathTime + (suddenDeathTimePerLife * suddenDeathLives);
			print("Time until Sudden Death: ", suddenDeathMaxTime);
			isSuddenDeath = false;
		GameManager.Manager.GameModeRulesAreSet();
			
func _process(delta: float) -> void:
	if(Network.IsHost() && !GameManager.Manager.gameFinished):
		if(!isSuddenDeath):
			if(!countingDownSuddenDeath):
				var mostLives = 0;
				for netBall : NetBall in GameManager.Manager.balls.values():
					var controller = netBall.ballController;
					if(controller.lives > mostLives):
						mostLives = controller.lives;
				
				if(mostLives <= maxLivesForSuddenDeath):
					countingDownSuddenDeath = true;
			else:
				suddenDeathTime += delta;
				
				if(!suddenDeathWarningShown && suddenDeathTime > suddenDeathMaxTime - suddenDeathWarningTime):
					suddenDeathWarningShown = true;
					ShowSuddenDeathSoonWarning.rpc();
					
				if(suddenDeathTime >= suddenDeathMaxTime):
					isSuddenDeath = true;
					ShowSuddenDeathNowWarning.rpc();
					GameManager.Manager.collectibleManager.collectibleSpawnTime = GameManager.Manager.collectibleManager.collectibleSpawnTime * suddenDeathHealthRespawnMultiplier;
					ring.enabled = true;
				pass;
		pass;
	

@rpc("authority", "call_local")
func ShowSuddenDeathSoonWarning():
	suddenDeathAnimator.play("soon");
	pass;
	
@rpc("authority", "call_local")
func ShowSuddenDeathNowWarning():
	suddenDeathAnimator.play("now");
	pass;
