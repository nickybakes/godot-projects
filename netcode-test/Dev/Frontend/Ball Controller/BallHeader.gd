extends Header
class_name BallHeader;

@export var healthLabel : Label;
@export var staminaBar : TextureProgressBar;
@export var noStamLabel : Label;
@export_range(0.0, 1.0, .01) var noStamCooldownThreshold : float = .1;
@export var staminaBarAlpha : Curve;


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	FollowTarget(delta);
	pass

func DisplayStamina(stat : StatRefill):
	staminaBar.value = stat.percent;
	staminaBar.modulate.a = staminaBarAlpha.sample(stat.percent);
	noStamLabel.visible = stat.percent == 0 && stat.cooldown >= noStamCooldownThreshold;

func DisplayHealth(percent : float):
	healthLabel.text = GetPercentageString(percent);

func GetPercentageString(percent : float) -> String:
	return "%.0f" % [percent * 100.0];
