extends NetObject
class_name Cursor

@export var transform: Node3D
@export var sprite: Sprite3D
@export var text: Label3D
@export var textShadow: Label3D

@export var normalizedPosition : Vector2;
var currentNormalizedPosition : Vector2;

var playerNumber : int;
var playerToken : PlayerToken;

var requestedColorCycle : bool;

func DoSpawnParams():
	if(spawnParams.has("playerNumber")):
		playerNumber = spawnParams["playerNumber"];
	if(spawnParams.has("normalizedPosition")):
		normalizedPosition = spawnParams["normalizedPosition"];
		currentNormalizedPosition = spawnParams["normalizedPosition"];
		
	if(CursorManager.Manager):
		CursorManager.Manager.CursorAdded(playerNumber, self);
		CursorManager.Manager.SetTransformFromNormalizedPosition(currentNormalizedPosition, transform);
			
	text.text = str("P", playerNumber);
	textShadow.text = text.text;
	
	playerToken = LobbyManager.Lobby.GetPlayerTokenByPlayerNumber(playerNumber);
	
	UpdateColor();
	
	UpdateMode(playerToken.mode);
	playerToken.ModeChanged.connect(UpdateMode);
	UpdateCustomization(playerToken.customization.GetParams());
	playerToken.CustomizationChanged.connect(UpdateCustomization);
	
	playerToken.OwnerChanged.connect(ChangeOwner);
	
	pass;

func ChangeOwner(oldOwner : int, newOwner : int):
	GameNetManager.GameNet.netObjectManager.ChangeNetObjectOwner.rpc(id, newOwner, false);
	pass;

func _process(delta: float) -> void:
	if(!playerToken):
		return;
				
	if(CursorManager.Manager != null):
		if(isDummy):
			currentNormalizedPosition = lerp(currentNormalizedPosition, normalizedPosition, .5);
		elif(playerToken.mode == PlayerToken.Mode.Player && playerToken.inputDevice != null):
			currentNormalizedPosition = CursorManager.Manager.MoveNormalizedPosition(currentNormalizedPosition, playerToken.inputDevice.moveInput, delta);
			normalizedPosition = currentNormalizedPosition;
			#if(inputDevice.inputBuffer.IsActionJustPressedThisFrame(Enums.InputAction.ToggleInvert, 1)):
				#playerToken.customization.invertChargeAim = !playerToken.customization.invertChargeAim;
				#pass;
			if(!requestedColorCycle && playerToken.inputDevice.inputBuffer.IsActionJustPressedThisFrame(Enums.InputAction.CycleColorNext, 1)):
				requestedColorCycle = true;
				CustomizationManager.Manager.CycleColor(playerToken.customization.colorIndex, 1, playerNumber);
				pass;
			if(!requestedColorCycle && playerToken.inputDevice.inputBuffer.IsActionJustPressedThisFrame(Enums.InputAction.CycleColorPrev, 1)):
				requestedColorCycle = true;
				CustomizationManager.Manager.CycleColor(playerToken.customization.colorIndex, -1, playerNumber);
				pass;
			
		CursorManager.Manager.SetTransformFromNormalizedPosition(currentNormalizedPosition, transform);

func UpdateMode(newMode : PlayerToken.Mode):
	match(newMode):
		PlayerToken.Mode.Disabled:
			transform.visible = false;
			ResetPosition();
		PlayerToken.Mode.Player:
			ResetPosition();
			transform.visible = true;
		PlayerToken.Mode.Bot:
			transform.visible = false;
			
func UpdateCustomization(customizationParams : Dictionary):
	UpdateColor();

func UpdateColor():
	if(CursorManager.Manager):
		sprite.modulate = CursorManager.Manager.cursorCustomizationDirectory.cursorColors[playerToken.customization.colorIndex];
	requestedColorCycle = false;

func ResetPosition():
	if(spawnParams.has("normalizedPosition")):
		normalizedPosition = spawnParams["normalizedPosition"];
		currentNormalizedPosition = spawnParams["normalizedPosition"];

func _exit_tree() -> void:
	if(CursorManager.Manager != null):
		CursorManager.Manager.CursorRemoved(playerNumber);
