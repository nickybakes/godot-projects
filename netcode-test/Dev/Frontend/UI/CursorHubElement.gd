extends HubElement
class_name CursorHubElement

@export var playerContainer : Control;
@export var botContainer : Control;

@export var botNumberLabel : Label;

@export var colorBar : CanvasItem;
@export var playerNumberLabel : Label;
@export var lineTrackerStartPoint : Control;
@export var accountDisplay : AccountDisplay;
@export var trackerLine : TrackerLine;
@export var customization : CursorCustomizationDirectory;
@export var speedAlphaMultiply : float = 3.0;

@export var invertChargeAim : Control;

var cursor : Cursor;
var playerToken : PlayerToken;

var previousCursorPosition := Vector2.ZERO;

func Setup(id : int, hub : Hub, params := {}):
	super(id, hub, params);
	
	playerToken = LobbyManager.Lobby.GetPlayerTokenByPlayerNumber(id);
	#playerToken.PlayerNumberChanged.connect(PlayerNumberChanged);
	
	playerNumberLabel.text = str("P", playerToken.playerNumber);
	botNumberLabel.text = str("P", playerToken.playerNumber);
	
	cursor = CursorManager.Manager.cursors[id];
	
	trackerLine.Setup(id);
	trackerLine.startPointTarget = lineTrackerStartPoint;
	trackerLine.endPointTarget = cursor.transform;
	
	UpdateMode(playerToken.mode);
	playerToken.ModeChanged.connect(UpdateMode);
	playerToken.OwnerChanged.connect(UpdateAccount);
	
	UpdateCustomization(playerToken.customization.GetParams());
	playerToken.CustomizationChanged.connect(UpdateCustomization);
	
	#if(playerToken.isBot):
		#playerContainer.visible = false;
		#botContainer.visible = true;
		#
		#trackerLine.visible = false;
		#
		#botNumberLabel.text = str("P", id);
		#
		#pass;
	#else:
		#playerContainer.visible = true;
		#botContainer.visible = false;
		#
		#playerNumberLabel.text = str("P", id);
		#
		#cursor = CursorManager.Manager.cursors[id];
		#cursor.hubElement = self;
		#
		#var connection : Connection = Network.currentLobby.connections[playerToken.ownerId];
		#var accountId : int = connection.accountId;
		#accountDisplay.Setup(accountId);
		#
		#trackerLine.visible = true;
		#trackerLine.Setup(id);
		#trackerLine.startPointTarget = lineTrackerStartPoint;
		#trackerLine.endPointTarget = cursor.transform;
		#trackerLine.heartbeat = 1.0;
		#trackerLine.alphaMultiply = 8.0;
		#
	#UpdateColor();
	
	pass;

func UpdateMode(newMode : PlayerToken.Mode):
	match(newMode):
		PlayerToken.Mode.Disabled:
			visible = false;
			trackerLine.visible = false;
		PlayerToken.Mode.Player:
			visible = true;
			playerContainer.visible = true;
			botContainer.visible = false;
			trackerLine.visible = true;
			trackerLine.heartbeat = 1.0;
			trackerLine.alphaMultiply = 8.0;
			UpdateAccount(0, playerToken.ownerId);
		PlayerToken.Mode.Bot:
			visible = true;
			playerContainer.visible = false;
			botContainer.visible = true;
			trackerLine.visible = false;
	parentHub.ReorderElements();

func UpdateAccount(oldOwner : int, newOwner : int):
	if(playerToken.ownerId != 0 && Network.currentLobby && playerToken != null):
		if(Network.currentLobby.isLocal || playerToken.mode == PlayerToken.Mode.Disabled):
			accountDisplay.SetAvatarTexture(AccountManager.PLACEHOLDER_AVATAR);
			accountDisplay.SetDisplayName(AccountManager.GetLocalAccountName(playerToken.playerNumber));
		elif(playerToken.mode == PlayerToken.Mode.Player):
			var connection : Connection = Network.currentLobby.connections[playerToken.ownerId];
			var accountId : int = connection.accountId;
			accountDisplay.Setup(accountId);
			
func PlayerNumberChanged(oldNumber : int, newNumber : int):
	id = newNumber;
	botNumberLabel.text = str("P", id);
	
	parentHub.ReorderElements();
	pass;

func UpdateInvertChargeAim(inverted : bool):
	invertChargeAim.visible = inverted;

func UpdateCustomization(customizationParams : Dictionary):
	UpdateColor();
	
func UpdateColor():
	colorBar.modulate = customization.cursorColors[playerToken.customization.colorIndex];
	trackerLine.SetColorIndex(playerToken.customization.colorIndex);

func _process(delta: float) -> void:
	if(!visible):
		return;
	
	
	match(playerToken.mode):
		PlayerToken.Mode.Disabled:
			pass;
		PlayerToken.Mode.Player:
			if(cursor):
				var speed = (cursor.currentNormalizedPosition - previousCursorPosition).length() * delta;
				trackerLine.goalAlphaMultiply = max(speed * speedAlphaMultiply, 1.0);
				previousCursorPosition = cursor.currentNormalizedPosition;
				#if(playerToken):
					#UpdateInvertChargeAim(playerToken.customization.invertChargeAim);
			trackerLine.FollowTarget(delta);
		PlayerToken.Mode.Bot:
			pass;
			
func _exit_tree() -> void:
	trackerLine.queue_free();
