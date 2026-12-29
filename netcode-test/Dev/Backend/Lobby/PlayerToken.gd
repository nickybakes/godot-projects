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

var isBot : bool;

signal CustomizationChanged(customizationParams : Dictionary);
signal PlayerNumberChanged(oldNumber : int, newNumber : int);
signal ModeChanged(newMode : PlayerToken.Mode);

@export var customization : PlayerCustomization;

var inputDevice : InputDevice;

@rpc("authority", "call_local")
func SetHuman(clientId : int, newDeviceId : int, customizationParams : Dictionary):
	SetOwner(clientId);
	if(Network.myId == clientId):
		SetInputDevice(newDeviceId);
	ChangeCustomization(customizationParams);
	ChangeMode(PlayerToken.Mode.Player);
	LobbyManager.Lobby.PlayerJoinAccepted.emit(self);
	CustomizationManager.Manager.playerNumberToColorIndex.set(playerNumber, customization.colorIndex);
	pass;

@rpc("any_peer", "call_local")
func SetDisabled():
	SetOwner(1);
	SetInputDevice(-1);
	ChangeMode(PlayerToken.Mode.Disabled);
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
	if(spawnParams.has("isBot")):
		isBot = spawnParams["isBot"];
	originalOwnerId = ownerId;
	#if(originalOwnerId == Network.myId && deviceId != -1):
		#if(isBot):
			#inputDevice = InputDeviceBot.new();
			#add_child(inputDevice);
			#pass;
		#else:
			#inputDevice = InputManager.GetInputDevice(deviceId);
		
	Network.LogStr("Player joined: ", playerNumber);
	
func GetSpawnParams():
	spawnParams.set("customization", customization.GetParams());
	spawnParams.set("playerNumber", playerNumber);
	spawnParams.set("mode", mode);
	spawnParams.set("isBot", isBot);
	return spawnParams;

func OwnerDisconnected():
	SetDisabled.rpc();

func _ready() -> void:
	LobbyManager.Lobby.PlayerTokenCreated(self);
