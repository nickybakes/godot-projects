extends NetObject
class_name PlayerToken

enum Mode{
	Disabled,
	Player,
	Bot,
}

var playerNumber : int;
var mode : Mode;
var deviceId : int;
var originalOwnerId : int;

signal CustomizationChanged(customizationParams : Dictionary);
signal PlayerNumberChanged(oldNumber : int, newNumber : int);
signal ModeChanged(newMode : PlayerToken.Mode);

@export var customization : PlayerCustomization;

var inputDevice : InputDevice;

@rpc("authority", "call_local")
func SetHuman(clientId : int, newDeviceId : int, customizationParams : Dictionary):
	ChangeMode(PlayerToken.Mode.Player);
	SetOwner(clientId);
	if(Network.myId == clientId):
		SetInputDevice(newDeviceId);
	ChangeCustomization(customizationParams);
	CustomizationManager.Manager.playerNumberToColorIndex.set(playerNumber, customization.colorIndex);
	LobbyManager.Lobby.PlayerJoinAccepted.emit(self);
	LobbyManager.Lobby.PlayerListUpdated.emit();
	pass;

@rpc("authority", "call_local")	
func SetBot():
	ChangeMode(PlayerToken.Mode.Bot);
	SetOwner(1);
	SetInputDevice(-1);
	LobbyManager.Lobby.PlayerListUpdated.emit();
	pass;

@rpc("any_peer", "call_local")
func SetDisabled():
	ChangeMode(PlayerToken.Mode.Disabled);
	SetOwner(1);
	SetInputDevice(-1);
	LobbyManager.Lobby.PlayerListUpdated.emit();
	pass;

@rpc("any_peer", "call_local")
func SetInputDevice(newDeviceId : int):
	deviceId = newDeviceId;
	if(deviceId != -1):
		inputDevice = InputManager.GetInputDevice(deviceId);
	else:
		inputDevice = null;

@rpc("any_peer", "call_local")
func ChangeCustomization(customizationParams : Dictionary):
	customization.LoadFromParams(customizationParams);
	CustomizationManager.Manager.playerNumberToColorIndex.set(playerNumber, customization.colorIndex);
	CustomizationChanged.emit(customizationParams);

@rpc("any_peer", "call_local")
func ChangeMode(newMode : PlayerToken.Mode):
	mode = newMode;
	ModeChanged.emit(mode);

@rpc("any_peer", "call_local")
func ChangePlayerNumber(newNumber : int):
	var oldNumber = playerNumber;
	playerNumber = newNumber;
	PlayerNumberChanged.emit(oldNumber, newNumber);

func DoSpawnParams() -> void:
	if(spawnParams.has("playerNumber")):
		playerNumber = spawnParams["playerNumber"];
	if(spawnParams.has("deviceId")):
		deviceId = spawnParams["deviceId"];
	if(spawnParams.has("mode")):
		mode = spawnParams["mode"];
	if(spawnParams.has("customization")):
		customization.LoadFromParams(spawnParams["customization"]);
	originalOwnerId = ownerId;
	
	LobbyManager.Lobby.PlayerListUpdated.emit();	
	Network.LogStr("Player joined: ", playerNumber);
	
func GetSpawnParams():
	spawnParams.set("customization", customization.GetParams());
	spawnParams.set("playerNumber", playerNumber);
	spawnParams.set("mode", mode);
	return spawnParams;

func OwnerDisconnected():
	SetDisabled.rpc();

func _ready() -> void:
	LobbyManager.Lobby.PlayerTokenCreated(self);
