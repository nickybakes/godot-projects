extends Node
class_name GameManager

static var Manager : GameManager;

var ballPrefabPath := "uid://2rolpfky2ye3";

var balls : Dictionary[int, NetBall];

@export var gameModeControllersDict : Dictionary[Enums.GameMode, String];

@export var collectibleManager : CollectibleManager;

var gameModeController : GameModeController;

var gameTime : float;

@export var gameFinishBufferTime = 3.0;
@export var gameFinishedMessage : Control;
@export var resultsView : ResultsView;

@export var cameraShakeScalarPerAlivePlayer : Array[float];
@export var healthRegenScalarPerAlivePlayer : Array[float];
@export var healthRegenCooldownScalarPerAlivePlayer : Array[float];
@export var healthCollectibleSpawnTimeScalarPerAlivePlayer : Array[float];

var gameFinished : bool;
var finishedSubState : SubState;

var infiniteLives : bool;
var numLives : int = 5;

var gameMechanics : Array[GameMechanic];
var gamePlayerLogs : Dictionary[int, GamePlayerLog] = {};

var numPlayersAlive : int = 0;

func _ready() -> void:
	Manager = self;
	RenderingServer.global_shader_parameter_set("ringRadius", 999999);
	RenderingServer.global_shader_parameter_set("ringPosition", Vector2.ZERO);
	gameMechanics = [];
	gameFinishedMessage.visible = false;
	resultsView.visible = false;
	if(Network.IsHost()):
		collectibleManager.SpawnInitialPool();
		SpawnGameModeController();
	else:
		rpc_id(1, "RequestLogSync", Network.myId);
		
		
func _process(delta: float) -> void:
	CheckForEndGameInput();
	
	if(Network.IsHost() && gameModeController):
		gameTime += delta;
		gameModeController.gameTime = gameTime;
		
	if(gameFinished && finishedSubState):
		var newState = finishedSubState.Update(delta);
		match(finishedSubState.currentIndex):
			1:
				if(newState):
					ShowResults();
					pass;
	pass;
	
func GameModeRulesAreSet():
	LobbyManager.Lobby.matchOptions = LobbyManager.Lobby.actualMatchOptions;
	if(Network.IsHost()):
		SpawnPlayerBalls();
	pass;
	
func CheckForEndGameInput():
	if(LobbyManager.Lobby):
		for playerToken in LobbyManager.Lobby.playerTokens:
			if(playerToken.inputDevice):
				if(playerToken.inputDevice.inputBuffer.IsActionJustPressedThisFrame(Enums.InputAction.EndGame)):
					if(Network.IsHost()):
						RequestEndGame();
					else:
						rpc_id(1, 'RequestEndGame');
					pass;
	pass;
	
@rpc("any_peer", "call_remote")
func RequestEndGame():
	if(gameModeController):
		GameNetManager.GameNet.netObjectManager.DestroyNetObject(gameModeController.id);
	GameManager.Manager.DestroyAllGameMechanics();
	GameManager.Manager.collectibleManager.DestroyAllCollectibles();
	GameManager.Manager.DestroyAllBalls();
	LobbyManager.Lobby.ReturnToLobby.rpc();
	GameNetManager.GameNet.netSceneManager.SwitchScene(SceneManager.SCENE.LobbyScene);
	pass;

@rpc("authority", "call_local")
func FinishGame():
	finishedSubState = SubState.new([gameFinishBufferTime]);
	gameFinished = true;
	gameFinishedMessage.visible = true;
	
func ShowResults():
	gameFinishedMessage.visible = false;
	resultsView.visible = true;
	resultsView.DisplayResults();
	gameModeController.OnResultsShown();
	CameraManager.CM.SetBlur(true);
	GamerView.View.hub.visible = false;
	GamerView.View.HideAllTrackerLines();

func SpawnGameModeController():
	if(LobbyManager.Lobby):
		var gameMode = LobbyManager.Lobby.matchOptions[Enums.MatchOption.GameMode] as Enums.GameMode;
		LobbyManager.Lobby.actualMatchOptions = LobbyManager.Lobby.matchOptions;
		if(gameMode == Enums.GameMode.Random):
			gameMode = LobbyManager.Lobby.randomGameModeSelection.pick_random();
			LobbyManager.Lobby.matchOptions = LobbyManager.Lobby.matchOptionsForRandomGameMode[gameMode].defaultMatchOptions;
		var path = gameModeControllersDict[gameMode];
		GameNetManager.GameNet.netObjectManager.SpawnNetObject(path, {}, true);
	pass;

func SpawnPlayerBalls():
	if(LobbyManager.Lobby):
		var playerTokenArray : Array[PlayerToken] = [];
		for token in LobbyManager.Lobby.playerTokens:
			if(token.mode != PlayerToken.Mode.Disabled):
				playerTokenArray.push_back(token);
		
		var totalPlayers = playerTokenArray.size();
		
		for tokenNum in totalPlayers:
			var pickedPlayerToken : PlayerToken = playerTokenArray.pick_random();
			playerTokenArray.erase(pickedPlayerToken);
			var ballPosition = GameSceneSetup.GSS.GetSpawnPosition(tokenNum, totalPlayers);
			var spawnParams = {"playerNumber": pickedPlayerToken.playerNumber, "position": ballPosition, "velocity": Vector3.ZERO, "lives": numLives};
			GameNetManager.GameNet.netObjectManager.SpawnNetObjectWithOwnerId(ballPrefabPath, spawnParams, pickedPlayerToken.ownerId);
			pass;
	pass;


func BallAdded(playerNumber : int, ball : NetBall):
	balls.set(playerNumber, ball);
	numPlayersAlive += 1;
	GamerView.View.hub.SpawnElement(playerNumber);
	
	var newLog = GamePlayerLog.new(playerNumber);
	gamePlayerLogs.set(playerNumber, newLog);
	
	CameraManager.CM.shaker.shakeScalar = GetCameraShakeScalar();
	collectibleManager.collectibleSpawnTimeScale = GetHealthCollectibleSpawnTimeScalar();
	
func BallRemoved(playerNumber : int):
	numPlayersAlive -= 1;
	balls.erase(playerNumber);

func DestroyAllGameMechanics():
	for gameMechanic in gameMechanics:
		GameNetManager.GameNet.netObjectManager.DestroyNetObject(gameMechanic.id);
	pass;
	
func DestroyAllBalls():
	for playerNumber in balls.keys():
		GameNetManager.GameNet.netObjectManager.DestroyNetObject(balls[playerNumber].id);
	pass;
	
@rpc("any_peer", "call_remote")
func RequestGameStateSync(requesterId : int):
	rpc_id(requesterId, "AcceptGameStateSync", gameFinished);
	pass;
	
@rpc("authority", "call_remote")
func AcceptGameStateSync(isGameFinished : bool):
	if(isGameFinished):
		FinishGame();
	
@rpc("any_peer", "call_remote")
func RequestLogSync(requesterId : int):
	var logs = [];
	for log : GamePlayerLog in gamePlayerLogs.values():
		logs.push_back(log.GetAsDict());
	rpc_id(requesterId, "AcceptLogSync", logs);
	pass;
	
@rpc("authority", "call_remote")
func AcceptLogSync(logs : Array):
	for log : Dictionary in logs:
		var newLog = GamePlayerLog.new(log["playerNumber"]);
		newLog.ParseDict(log);
		gamePlayerLogs.set(log["playerNumber"], newLog);
	rpc_id(1, "RequestGameStateSync", Network.myId);
	pass;
	
@rpc("any_peer", "call_local")
func LogDamageTaken(activator : int, victim : int, type : Enums.DamageType, amount : float):
	gamePlayerLogs[activator].damageDealtToPlayers[victim] += amount;
	gamePlayerLogs[victim].damageTakenFromPlayers[activator] += amount;
	gameModeController.OnDamageTaken(activator, victim, type, amount);
	pass;

@rpc("any_peer", "call_local")
func LogDamageBlocked(attacker : int, blocker : int, amount : float):
	gamePlayerLogs[blocker].damageIBlockedFromPlayers[attacker] += amount;
	gamePlayerLogs[attacker].damagePlayersBlockedFromMe[blocker] += amount;
	gameModeController.OnDamageBlocked(attacker, blocker, amount);
	pass;
	
@rpc("any_peer", "call_local")
func LogKnockOut(activator : int, victim : int):
	if(activator != -1):
		gamePlayerLogs[activator].knockOutsDealtToPlayers[victim] += 1;
		gamePlayerLogs[victim].knockOutsDealtToMe[activator] += 1;
	gameModeController.OnKnockOut(activator, victim);
	pass;
	
@rpc("any_peer", "call_local")
func LogElimination(activator : int, victim : int):
	numPlayersAlive -= 1;
	CameraManager.CM.shaker.shakeScalar = GetCameraShakeScalar();
	collectibleManager.collectibleSpawnTimeScale = GetHealthCollectibleSpawnTimeScalar();
	if(activator != -1):
		gamePlayerLogs[activator].eliminationsDoneByMe[victim] += 1;
		gamePlayerLogs[victim].eliminatedBy = activator;
	gameModeController.OnElimination(activator, victim);
	pass;


func GetCameraShakeScalar() -> float:
	return cameraShakeScalarPerAlivePlayer[clamp(numPlayersAlive, 0, cameraShakeScalarPerAlivePlayer.size() - 1)];
	
func GetHealthRegenScalar() -> float:
	return healthRegenScalarPerAlivePlayer[clamp(numPlayersAlive, 0, healthRegenScalarPerAlivePlayer.size() - 1)];

func GetHealthRegenCooldownScalar() -> float:
	return healthRegenCooldownScalarPerAlivePlayer[clamp(numPlayersAlive, 0, healthRegenCooldownScalarPerAlivePlayer.size() - 1)];
	
func GetHealthCollectibleSpawnTimeScalar() -> float:
	return healthCollectibleSpawnTimeScalarPerAlivePlayer[clamp(numPlayersAlive, 0, healthCollectibleSpawnTimeScalarPerAlivePlayer.size() - 1)];
