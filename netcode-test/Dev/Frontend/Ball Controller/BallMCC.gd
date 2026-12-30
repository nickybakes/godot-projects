extends ModularCharacterController
class_name BallMCC

@export var visuals : BallVisuals;
@export var defaultPhysics : BallPhysics;
@export var traits : BallTraits;
@export var defaultState : BallState;

@export_category("Current Storages")
@export var currentPhysicsStorage : StorageNode;
@export var currentStateStorage : StorageNode;

@export_category("Stats")
@export var staminaStat : StatRefill;
@export var healthStat : StatRefill;
@export var electricStat : StatFill;
@export var invulnStat : StatFill;

@export_category("Hit Boxes and Regions")
@export var hitbox : HitBox;
@export var deflectRegion : HitRegion;
@export var strikeRegion : HitRegion;
@export var grabRegion : HitRegion;
@export var slamRegion : HitRegion;
@export var autoAimRegion : HitRegion;

@export_category("Cooldowns")
@export var jumpCooldown : Cooldown;
@export var chargeCooldown : Cooldown;
@export var blockCooldown : Cooldown;
@export var removeBlockCooldown : Cooldown;
@export var strikeCooldown : Cooldown;
@export var deflectCooldown : Cooldown;
@export var grabCooldown : Cooldown;
@export var slamCooldown : Cooldown;
@export var stickyBounceCooldown : Cooldown;

var interactive : bool = true;

var score : float;
var playerNumber : int;
var playerToken : PlayerToken;
var knockedOut : bool;
var eliminated : bool;
var respawnTimer : float;
var lives : int;

var clash : bool;

var blocking : bool;
var blockBuffer : float;
var successfulBlock : bool;

var mostRecentDamageDealerId : int = -1;

var grabVictims : Array[BallMCC];
var grabParent : BallMCC;
var grabParentElectric : float;
var grabVictimIndex : int;
var grabVictimTotal : int;
var grabVictimAngleOffset : float;

var slamIgnore : Array[BallMCC] = [];

var autoAimCooldown : float;
var moveCooldown : float = 1.0;

var strikePrioritied : bool

var allStates : Array[BallState];
var currentState : BallState;
var previousState : BallState;

func GetTraits() -> BallTraits:
	return traits;

func SetupStates():
	allStates = [];
	var index = 0;
	for child in statesParent.get_children():
		if(child is BallState):
			allStates.push_back(child as BallState);
			var state : BallState = child as BallState;
			state.mcc = self;
			state.stateIndex = index;
			index += 1;

func GetDefaultState() -> BallState:
	return defaultState;

func GetDefaultPhysics() -> BallPhysics:
	return defaultPhysics;

func GetState(index : int) -> BallState:
	return allStates[index];
	
func GetTotalStates() -> int:
	return allStates.size();
	
func GetPhysics() -> BallPhysics:
	return currentPhysics;
	
func DoStateTransition(nextState : MCCState, params : Dictionary = {}):
	previousState = currentState;
	currentState = nextState;
	currentStateStorage.storedNode = currentState;
	
	previousState.ExitState();
	if(updatePhysics):
		previousState.ExitStatePhysics();
	if(updateVisuals):
		previousState.ExitStateVisuals();
		
	currentState.StartState(previousState.exitStateParams.merged(params));
	if(updatePhysics):
		currentState.StartStatePhysics(previousState.exitPhysicsParams.merged(params));
	if(updateVisuals):
		currentState.StartStateVisuals(previousState.exitVisualsParams.merged(params));
	pass;
	
func DoStateTransitionByIndex(nextStateIndex : int):
	DoStateTransition(allStates[nextStateIndex]);
	
func CalculateRequestedMoveDirection(delta : float):
	if(inputDevice):
		requestedMoveDirection = Vector3(inputDevice.moveInput.x, 0, -inputDevice.moveInput.y);
		
func IsStriking() -> bool:
	return currentSpeed >= traits.minRequiredStrikeSpeed && strikeCooldown.IsCooledDown() && invulnStat.value == 0.0 && interactive && !blocking;

func TakeDamageFromStrike(activator : BallMCC, activatorSpeed : float, activatorElectric : float) -> float:
	if(GameManager.Manager.gameFinished):
		return 0;
	mostRecentDamageDealerId = activator.playerNumber;
	var damageCalc = DamageCalcStrike(activator, activatorSpeed, activatorElectric);
	damageCalc = min(damageCalc, healthStat.value);
	if(updatePhysics):
		GameManager.Manager.LogDamageTaken.rpc(activator.playerNumber, playerNumber, Enums.DamageType.Strike, damageCalc);
		healthStat.Spend(damageCalc);
	return damageCalc;
	
func BlockDamageFromStrike(activator : BallMCC, activatorSpeed : float, activatorElectric : float) -> float:
	if(GameManager.Manager.gameFinished):
		return 0;
	successfulBlock = true;
	var damageCalc = DamageCalcStrike(activator, activatorSpeed, activatorElectric);
	damageCalc = min(damageCalc, healthStat.value);
	if(updatePhysics):
		GameManager.Manager.LogDamageBlocked.rpc(activator.playerNumber, playerNumber, damageCalc);
	return damageCalc;
	
func TakeDamageFromSlam(activator : BallMCC, activatorSpeed : float, activatorElectric : float) -> float:
	if(GameManager.Manager.gameFinished):
		return 0;
	mostRecentDamageDealerId = activator.playerNumber;
	var damageCalc = DamageCalcSlam(activator, activatorSpeed, activatorElectric);
	damageCalc = min(damageCalc, healthStat.value);
	if(updatePhysics):
		GameManager.Manager.LogDamageTaken.rpc(activator.playerNumber, playerNumber, Enums.DamageType.Slam, damageCalc);
		healthStat.Spend(damageCalc);
	return damageCalc;
	
func BlockDamageFromSlam(activator : BallMCC, activatorSpeed : float, activatorElectric : float) -> float:
	if(GameManager.Manager.gameFinished):
		return 0;
	successfulBlock = true;
	var damageCalc = DamageCalcSlam(activator, activatorSpeed, activatorElectric);
	damageCalc = min(damageCalc, healthStat.value);
	if(updatePhysics):
		GameManager.Manager.LogDamageBlocked.rpc(activator.playerNumber, playerNumber, damageCalc);
	return damageCalc;
	
func TakeDamageFromGrab(activator : BallMCC, activatorElectric : float) -> float:
	if(GameManager.Manager.gameFinished):
		return 0;
	mostRecentDamageDealerId = activator.playerNumber;
	var damageCalc = DamageCalcGrab(activator, activatorElectric);
	damageCalc = min(damageCalc, healthStat.value);
	if(updatePhysics):
		GameManager.Manager.LogDamageTaken.rpc(activator.playerNumber, playerNumber, Enums.DamageType.Grab, damageCalc);
		healthStat.Spend(damageCalc);
	return damageCalc;
	
func DamageCalcStrike(activator : BallMCC, activatorSpeed : float, activatorElectric : float) -> float:
	var damageCalc = (traits.baseStrikeDamage + (activatorElectric * traits.strikeDamageElectricMultScalar)) * (activatorSpeed * traits.strikeDamageSpeedScalar);
	damageCalc = min(damageCalc, traits.maxStrikeDamage);
	damageCalc *= GameManager.Manager.gameModeController.GetDamageScale();
	return damageCalc;
	
func DamageCalcSlam(activator : BallMCC, activatorSpeed : float, activatorElectric : float) -> float:
	var damageCalc = (traits.baseSlamDamage + (activatorElectric * traits.slamDamageElectricMultScalar)) * (activatorSpeed * traits.slamDamageSpeedScalar);
	damageCalc = min(damageCalc, traits.maxSlamDamage);
	damageCalc *= GameManager.Manager.gameModeController.GetDamageScale();
	return damageCalc;
	
func DamageCalcGrab(activator : BallMCC, activatorElectric : float) -> float:
	var damageCalc = traits.baseGrabDamage + (activatorElectric * traits.grabDamageElectricMultScalar);
	damageCalc *= GameManager.Manager.gameModeController.GetDamageScale();
	return damageCalc;

func _ready() -> void:
	SetupStates();
	currentPhysics = GetDefaultPhysics();
	currentPhysicsStorage.storedNode = currentPhysics;
	currentState = GetDefaultState();
	currentStateStorage.storedNode = currentState;
	previousState = currentState;
	currentPhysics.mcc = self;
	MoveToGround();

func _physics_process(delta: float) -> void:
	CalculateBasicStats(delta);
	autoAimCooldown += delta;
	if(updatePhysics && GameManager.Manager):
		currentState.ProcessPhysics(delta);
	pass;
	
func _process(delta: float) -> void:
	
	moveCooldown = move_toward(moveCooldown, 1.0, delta);
	
	blockBuffer = move_toward(blockBuffer, 0, delta);
	
	currentState.Process(delta);
	strikeRegion.ScaleRegion(currentSpeed, electricStat.percent);
	grabRegion.ScaleRegion(currentSpeed, electricStat.percent);
	autoAimRegion.ScaleRegion(currentSpeed, electricStat.percent);
	if(updateVisuals):
		visuals.ballHubElement.DisplayStamina(staminaStat.percent);
		visuals.header.DisplayStamina(staminaStat);
		visuals.ballHubElement.DisplayHealth(healthStat.percent);
		#if(playerToken):
			#visuals.ballHubElement.UpdateInvertChargeAim(playerToken.customization.invertChargeAim);
		visuals.UpdateElectricVisuals(electricStat.percent, delta);
		visuals.UpdateInvulnVisuals(invulnStat.value, delta);
		visuals.UpdateTrail(currentSpeed);
		currentState.ProcessVisuals(delta);
		
		var trackerLineMaxAlphaMultiply = visuals.profile.trackerLineSpeedAlphaMultiplyMaxPerAlivePlayers[min(GameManager.Manager.numPlayersAlive, visuals.profile.trackerLineSpeedAlphaMultiplyMaxPerAlivePlayers.size())];
		visuals.ballHubElement.trackerLine.goalAlphaMultiply = clamp(currentSpeed * visuals.profile.trackerLineSpeedAlphaMultiply, 1.0, trackerLineMaxAlphaMultiply);
