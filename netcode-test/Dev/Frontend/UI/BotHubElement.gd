extends HubElement
class_name BotHubElement

@export var colorBar : CanvasItem;
@export var customization : CursorCustomizationDirectory;

var playerToken : PlayerToken;

func Setup(id : int):
	super(id);
	
	#playerToken = LobbyManager.Lobby.GetPlayerTokenByPlayerNumber(id);
	
	UpdateColor();
	
	pass;
	
func UpdateColor():
	pass;
	#colorBar.modulate = customization.cursorColors[playerToken.customization.colorIndex];
