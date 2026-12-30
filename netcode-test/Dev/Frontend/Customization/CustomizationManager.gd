extends Node
class_name CustomizationManager


static var Manager : CustomizationManager;

@export var cursorCustomization : CursorCustomizationDirectory;

var playerNumberToColorIndex : Dictionary[int, int];

func _ready() -> void:
	Manager = self;
	if(Network.IsHost()):
		for token in LobbyManager.Lobby.playerTokens:
			playerNumberToColorIndex.set(token.playerNumber, token.customization.colorIndex);
		LobbyManager.Lobby.PlayerTokenCreatedSignal.connect(OnPlayerTokenCreated);

func OnPlayerTokenCreated(playerToken : PlayerToken):
	playerNumberToColorIndex.set(playerToken.playerNumber, playerToken.customization.colorIndex);
	pass;
	
func _exit_tree() -> void:
	if(LobbyManager.Lobby && Network.IsHost()):
		LobbyManager.Lobby.PlayerTokenCreatedSignal.disconnect(OnPlayerTokenCreated);	

func CycleColor(currentColor : int, direction : int, playerNumber : int):
	if(Network.IsHost()):
		RequestCycleColor(currentColor, direction, playerNumber);
	else:
		rpc_id(1, 'RequestCycleColor', currentColor, direction, playerNumber);
	pass;

@rpc("any_peer", "call_remote")
func RequestCycleColor(currentColor : int, direction : int, playerNumber : int):
	var newColorIndex : int = GetNextAvailableColor(currentColor, direction);
	
	#print(playerNumber, ": ", newColorIndex);
	playerNumberToColorIndex[playerNumber] = newColorIndex;
	var token = LobbyManager.Lobby.GetPlayerTokenByPlayerNumber(playerNumber);
	token.customization.colorIndex = newColorIndex;
	token.ChangeCustomization.rpc(token.customization.GetParams());
	pass;
	
func GetNextAvailableColor(currentColor : int, direction : int) -> int:
	var newColorIndex : int = currentColor;
	var conflict : bool = true;
	while(conflict):
		newColorIndex = wrapi(newColorIndex, 0, cursorCustomization.cursorColors.size());
		
		conflict = false;
		
		for conflictNumber in playerNumberToColorIndex.keys():
			var token = LobbyManager.Lobby.GetPlayerTokenByPlayerNumber(conflictNumber);
			if(token.mode == PlayerToken.Mode.Player && newColorIndex == playerNumberToColorIndex[conflictNumber]):
				conflict = true;
		
		if(conflict):
			newColorIndex += direction;
					
	return newColorIndex;
	
func GetAvailableColors() -> Array[int]:
	var result : Array[int] = [];
	for colorIndex in cursorCustomization.cursorColors.size():
		var conflict = false;
		
		for conflictNumber in playerNumberToColorIndex.keys():
			var token = LobbyManager.Lobby.GetPlayerTokenByPlayerNumber(conflictNumber);
			if(token.mode == PlayerToken.Mode.Player && colorIndex == playerNumberToColorIndex[conflictNumber]):
				conflict = true;
				break;
		
		if(!conflict):
			result.push_back(colorIndex);
		
	return result;
