extends HubElement
class_name BallHubElement

@export_group("Basics")
@export var colorBar : CanvasItem;
@export_range(0.0, 1.0, .01) var eliminatedAlpha : float = .5;
@export var playerNumberLabel : Label;
@export var customization : CursorCustomizationDirectory;
@export var alive : Control;
@export var respawning : Control;
@export var respawningClockLabel : Label;
@export var eliminated : Control;
@export var livesDisplay : LivesDisplay;

@export_group("Tracker Line")
@export var lineTrackerStartPoint : Control;
@export var trackerLine : TrackerLine;

@export_group("Health")
@export var healthAnimationPlayer : AnimationPlayer;
@export var healthIdleAnimationName : String;
@export var healthPulseAnimationName : String;
@export var healthLabel : Label;
@export var healthIcon : CanvasItem;
@export var healthLabelScaleMin = 1.0;
@export var healthLabelScaleMax = 2.0;
@export_range(0.0, 1.0, 0.01) var healthLabelBlinkOff = .15;
@export_range(0.0, 1.0, 0.01) var healthLabelBlinkThreshold = .3;
@export var healthLabelBlinkTime = 1.0;
@export var healthColor : Gradient;
@export var healthRotation : Curve;

@export_group("Stamina")
@export var staminaBar : TextureProgressBar;

@export_group("Controls")
@export var invertChargeAim : Control;

@export_group("Score")
@export var scoreChangeVisual : Control;
@export var scoreChangeLabel : Label;
@export var scoreChangeAnimator : AnimationPlayer
@export var scoreChangePositiveAnimationName : String;
@export var scoreChangeNegativeAnimationName : String;
@export var scoreChangePositiveColor : Color;
@export var scoreChangeNegativeColor : Color;

var healthBlinkTimer : float = 0.0;
var staminaBlinkTimer : float = 0.0;
var ballController : BallMCC;

var healthPulsing : bool = false;


func Setup(id : int, hub : Hub, params := {}):
	super(id, hub, params);
	playerNumberLabel.text = str("P", id);
	
	ballController = GameManager.Manager.balls[id].ballController;
	ballController.visuals.ballHubElement = self;
	
	trackerLine.visible = true;
	trackerLine.Setup(id);
	trackerLine.startPointTarget = lineTrackerStartPoint;
	trackerLine.endPointTarget = ballController;
	
	livesDisplay.Setup();
	livesDisplay.Display(ballController.lives);
	
	if(GameManager.Manager.infiniteLives):
		livesDisplay.visible = false;
	
	healthAnimationPlayer.play(healthIdleAnimationName);
	
	UpdateColor();
	
	ShowAlive();
	
	pass;
	
	
func UpdateColor():
	colorBar.modulate = customization.cursorColors[ballController.playerToken.customization.colorIndex];
	trackerLine.SetColorIndex(ballController.playerToken.customization.colorIndex);	

func DisplayStamina(percent : float):
	staminaBar.value = percent;
	pass;

func DisplayHealth(percent : float):
	healthLabel.text = GetPercentageString(percent);
	var newScale = lerp(healthLabelScaleMax, healthLabelScaleMin, percent);
	healthLabel.scale.x = newScale;
	healthLabel.scale.y = newScale;
	healthLabel.modulate = healthColor.sample(percent);
	healthLabel.rotation_degrees = healthRotation.sample(percent);
	
	if(!healthPulsing && percent <= healthLabelBlinkThreshold):
		healthAnimationPlayer.play(healthPulseAnimationName);
		healthPulsing = true;
	elif(healthPulsing && percent > healthLabelBlinkThreshold):
		healthAnimationPlayer.play(healthIdleAnimationName);
		healthPulsing = false;

func GetPercentageString(percent : float) -> String:
	return "%.0f" % [percent * 100.0];
	
func ShowAlive():
	respawning.visible = false;
	if(!GameManager.Manager.infiniteLives):
		livesDisplay.visible = true;
	eliminated.visible = false;
	alive.visible = true;
	colorBar.modulate.a = 1.0;
	
func ShowRespawning():
	respawning.visible = true;
	alive.visible = false;
	eliminated.visible = false;
	colorBar.modulate.a = 1.0;
	pass;
	
func UpdateRespawnClock(respawnTime : float):
	respawningClockLabel.text = "%.0f" % respawnTime;
	
func ShowEliminated():
	respawning.visible = false;
	livesDisplay.visible = false;
	alive.visible = false;
	eliminated.visible = true;
	colorBar.modulate.a = eliminatedAlpha;
	
func ShowScoreChange(change : float, decimal : bool = false):
	var finalString = '';
	if(decimal):
		finalString = "%.1f" % change;
	else:
		finalString = "%.0f" % roundf(change);
		
	if(change > 0):
		finalString = "+" + finalString;
		
	scoreChangeLabel.text = finalString;
	
	if(change >= 0):
		scoreChangeLabel.modulate = scoreChangePositiveColor;
		scoreChangeAnimator.play(scoreChangePositiveAnimationName);
	else:
		scoreChangeLabel.modulate = scoreChangeNegativeColor;
		scoreChangeAnimator.play(scoreChangeNegativeAnimationName);
		

func _process(delta: float) -> void:
	if(!visible):
		return;
	trackerLine.FollowTarget(delta);
	healthBlinkTimer += delta;
	if(healthBlinkTimer >= healthLabelBlinkTime):
		healthBlinkTimer = 0.0;
	pass;
	
func UpdateInvertChargeAim(inverted : bool):
	invertChargeAim.visible = inverted;

func _exit_tree() -> void:
	trackerLine.queue_free();
