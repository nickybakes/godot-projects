extends Control
class_name LobbyView

@onready var insideLobbyHost: Control = $"Inside Lobby Host"
@onready var insideLobbyMember: Control = $"Inside Lobby Member"
@onready var insideLobby: Control = $"Inside Lobby"


@export var zeroPlayersInstructions : Node3D;
@export var hub : Hub;

@export var playerJoiner : PlayerJoiner;

var gameStarted := false;


func _ready():
	if(Network.IsHost()):
		OnHostSuccess();
	else:
		OnJoinSuccess();
	LobbyManager.Lobby.PlayerListUpdated.connect(UpdatePlayerList);
	UpdatePlayerList();
	
		
func _process(delta: float) -> void:
	CheckForStartGameInput();
	pass;

func _exit_tree() -> void:
	if(LobbyManager.Lobby):
		LobbyManager.Lobby.PlayerListUpdated.disconnect(UpdatePlayerList);

func UpdatePlayerList():
	if(LobbyManager.Lobby.GetNumberOfHumanAndBotPlayers() == 0):
		zeroPlayersInstructions.visible = true;
		hub.visible = false;
	else:
		zeroPlayersInstructions.visible = false;
		hub.visible = true;
	
func CheckForStartGameInput():
	if(LobbyManager.Lobby):
		for playerToken in LobbyManager.Lobby.playerTokens:
			if(!playerToken.isDummy && playerToken.inputDevice && playerToken.mode == PlayerToken.Mode.Player):
				if(playerToken.inputDevice.inputBuffer.IsActionJustPressedThisFrame(Enums.InputAction.StartGame)):
					if(Network.IsHost()):
						RequestStartGame();
					else:
						rpc_id(1, 'RequestStartGame');
					pass;
	pass;
	
@rpc("any_peer", "call_remote")
func RequestStartGame():
	if(!gameStarted):
		gameStarted = true;
		LobbyManager.Lobby.StartGame.rpc();
		CursorManager.Manager.DestroyAllCursors();
		
		# Give random colors to bots
		var availableColors = CustomizationManager.Manager.GetAvailableColors();
		for playerToken in LobbyManager.Lobby.playerTokens:
			if(playerToken.mode == PlayerToken.Mode.Bot):
				var colorIndex = availableColors.pick_random();
				availableColors.erase(colorIndex);
				playerToken.customization.colorIndex = colorIndex;
				playerToken.ChangeCustomization.rpc(playerToken.customization.GetParams());
		
		var chosenMap = LobbyManager.Lobby.matchOptions[Enums.MatchOption.Map];
			
		if(chosenMap == Enums.Map.Random):
			chosenMap = LobbyManager.Lobby.randomMapSelection.pick_random() as Enums.Map;
			pass;
		
		var sceneToLoad = LobbyManager.Lobby.mapSelectionToSceneDict[chosenMap];
		GameNetManager.GameNet.netSceneManager.SwitchScene(sceneToLoad);
	pass;
	
func OnHostSuccess():
	insideLobbyHost.visible = true;
	insideLobbyMember.visible = false;
	insideLobby.visible = true;
	pass;
	
func OnJoinSuccess():
	insideLobbyHost.visible = false;
	insideLobbyMember.visible = true;
	insideLobby.visible = true;
	pass;

func AddBotButton():
	if(Network.IsHost()):
		playerJoiner.RequestAddBot();
	else:
		playerJoiner.rpc_id(1, 'RequestAddBot');
	pass;
	
func RemoveBotButton():
	if(Network.IsHost()):
		playerJoiner.RequestRemoveBot();
	else:
		playerJoiner.rpc_id(1, 'RequestRemoveBot');
	pass;

func stopHostButton():
	Network.DisconnectFromServer();
	
func leaveLobbyButton():
	Network.DisconnectFromServer();
	
const PRE_NET_BALL_01 = "uid://oq33tksc2sxh";
	
func spawnBallButton():
	var ballPosition = Vector3(randf() * 6 - 3, randf() * 5 - 2.5, -5);
	var spawnParams = {"position": ballPosition, "rotation": Vector3.ZERO, "scale": Vector3.ONE, "visible": true};
	GameNetManager.GameNet.netObjectManager.SpawnNetObject(PRE_NET_BALL_01, spawnParams, true);
	pass;
