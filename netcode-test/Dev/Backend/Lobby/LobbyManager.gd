extends Node
class_name LobbyManager;

static var Lobby : LobbyManager;

const MAX_PLAYERS = 8;

var playerTokenPath = "uid://4buqgu3qs5hk";

@export var desiredNumPlayers : int = 4;

var isInitialBotAdd : bool = true;

var playerTokens : Array[PlayerToken] = [];

signal PlayerTokenCreatedSignal(playerToken : PlayerToken);

signal PlayerJoinAccepted(playerToken : PlayerToken);
signal PlayerListUpdated();

var canPlayersJoin = true;
var canPlayersLeave = true;

var tokensSpawned : bool = false;

var matchOptions : Dictionary[Enums.MatchOption, int];
var actualMatchOptions : Dictionary[Enums.MatchOption, int];
@export var defaultMatchOptions : Dictionary[Enums.MatchOption, int];

@export var matchOptionsForRandomGameMode : Dictionary[Enums.GameMode, GameModeOptions];
@export var randomGameModeSelection : Array[Enums.GameMode];
@export var randomMapSelection : Array[Enums.Map];
@export var mapSelectionToSceneDict : Dictionary[Enums.Map, SceneManager.SCENE];

func _ready() -> void:
	matchOptions = defaultMatchOptions.duplicate();
	Lobby = self;
	if(!Network.IsHost()):
		rpc_id(1, "RequestHostMatchOptionsSync", Network.myId);

func RequestPlayerJoin():
	Network.Log("Player requested to join!");
	pass;
	
func CanPlayerJoin() -> bool:
	if(GetNumberOfHumanPlayers() >= MAX_PLAYERS):
		return false;
	if(!canPlayersJoin):
		return false;
	return true;
	
func CanBotJoin() -> bool:
	if(GetNumberOfHumanAndBotPlayers() >= MAX_PLAYERS):
		return false;
	return CanPlayerJoin();

func GetNumberOfHumanAndBotPlayers() -> int:
	var number = 0;
	for playerToken : PlayerToken in playerTokens:
		if(playerToken.mode == PlayerToken.Mode.Player || playerToken.mode == PlayerToken.Mode.Bot):
			number += 1;
	return number;

func GetNumberOfHumanPlayers() -> int:
	var number = 0;
	for playerToken : PlayerToken in playerTokens:
		if(playerToken.mode == PlayerToken.Mode.Player):
			number += 1;
	return number;
	
func CanPlayerLeave() -> bool:
	if(!canPlayersLeave):
		return false;
	return true;
	
func GetNextAvailablePlayerNumber(botsArePlayers := false) -> int:
	var number = 1;
	var isUnique = false;
	while(!isUnique):
		isUnique = true;
		for playerToken : PlayerToken in playerTokens:
			if(playerToken.mode == PlayerToken.Mode.Player || (botsArePlayers && playerToken.mode == PlayerToken.Mode.Bot)):
				if(number == playerToken.playerNumber):
					isUnique = false;
					number += 1;
					break;
	
	return number;

func GetLastBotPlayerNumber() -> int:
	var number = -1;
	for playerToken : PlayerToken in playerTokens:
		if(playerToken.mode == PlayerToken.Mode.Bot && playerToken.playerNumber > number):
			number = playerToken.playerNumber;
	
	return number;

func PlayerTokenCreated(playerToken : PlayerToken):
	playerTokens.push_back(playerToken);
	PlayerTokenCreatedSignal.emit(playerToken);
	
func PlayerJoined(playerToken : PlayerToken):
	PlayerJoinAccepted.emit(playerToken)
	
func HasLocalPlayerWithInputDevice(inputDevice : InputDevice) -> bool:
	for playerToken in playerTokens:
		if(playerToken.ownerId == Network.myId && playerToken.deviceId == inputDevice.device && playerToken.mode == PlayerToken.Mode.Player):
			return true;
		pass;
	return false;
	
func GetPlayerTokenByPlayerNumber(playerNumber : int) -> PlayerToken:
	var playerToken = playerTokens[0];
	for token in playerTokens:
		if(token.playerNumber == playerNumber):
			return token;
	return playerToken;

func _process(delta: float) -> void:
	if(!tokensSpawned && Network.IsHost()):
		if(GameNetManager.GameNet.netObjectManager != null):
			tokensSpawned = true;
			var number = 1;
			while number <= LobbyManager.Lobby.MAX_PLAYERS:
				var spawnParams = {"playerNumber": number, "deviceId": -1, "mode": PlayerToken.Mode.Disabled};
				var customizationParams = {"invertChargeAim" : false, "colorIndex": 0};
				spawnParams.set("customization", customizationParams);
				GameNetManager.GameNet.netObjectManager.SpawnNetObject(playerTokenPath, spawnParams, true);
				number += 1;
	pass;
	
@rpc("authority", "call_local")
func StartGame():
	canPlayersJoin = false;
	canPlayersLeave = false;
	
@rpc("authority", "call_local")
func ReturnToLobby():
	canPlayersJoin = true;
	canPlayersLeave = true;
	
@rpc("any_peer", "call_remote")
func RequestHostMatchOptionsSync(requesterId : int):
	rpc_id(requesterId, "AcceptMatchOptions", matchOptions);
	pass;
	
func SetMatchOptions(options : Dictionary[Enums.MatchOption, int]):
	if(Network.IsHost()):
		RequestSetMatchOptions(options);
	else:
		rpc_id(1, 'RequestSetMatchOptions', options);
		
@rpc("any_peer","call_remote")
func RequestSetMatchOptions(options : Dictionary[Enums.MatchOption, int]):
	rpc("AcceptMatchOptions", options);
	
@rpc("authority", "call_local")
func AcceptMatchOptions(options : Dictionary[Enums.MatchOption, int]):
	matchOptions = options;
	if(MatchOptions.Instance):
		MatchOptions.Instance.UpdateMatchOptions(matchOptions);
	pass;
