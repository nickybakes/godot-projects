extends BallState
class_name Charge

var chargeDirection := Vector3.DOWN;
var chargeAmount : float;
var staminaSpent : float;

func StartStateVisuals(params : Dictionary = {}):
	mcc.visuals.StartChargeVisual();
	mcc.visuals.StopStrikeVisual();
	
func StartStatePhysics(params : Dictionary = {}):
	super(params);
	staminaSpent = 0;

func ExitStateVisuals():
	super();
	mcc.visuals.StopChargeVisual();
	mcc.visuals.ChargeStretchBall(0.0);
	pass;
	
func ExitStatePhysics():
	super();
	mcc.chargeCooldown.Restart();
	if(staminaSpent < mcc.traits.chargeMinStaminaCost):
		mcc.staminaStat.Spend(max(mcc.traits.chargeMinStaminaCost - staminaSpent, 0))
	exitPhysicsParams.set('direction', chargeDirection)
	var speed = lerp(mcc.traits.minLaunchSpeed, mcc.traits.maxLaunchSpeed, chargeAmount)
	exitPhysicsParams.set('speed', speed);
	mcc.moveCooldown = 0;
	
func Process(delta : float):
	super(delta);
	var inputLength = mcc.requestedMoveDirection.length();
	chargeDirection.x = mcc.requestedMoveDirection.x;
	chargeDirection.y = lerp(-1.0, mcc.traits.chargeDirectionMaxY, inputLength);
	chargeDirection.z = mcc.requestedMoveDirection.z;
	
	if(mcc.playerToken.customization.invertChargeAim):
		chargeDirection.x *= -1.0;
		chargeDirection.z *= -1.0;
	
	chargeAmount = clamp(timeInState / mcc.traits.timeTilMaxCharge, 0.0, 1.0);
	
func ProcessVisuals(delta : float):
	mcc.visuals.RollBall(chargeAmount * mcc.visuals.profile.maxChargeRollSpeed, delta);
	mcc.visuals.ChargeStretchBall(chargeAmount);
	mcc.visuals.FaceDirection(chargeDirection, delta);
	pass;

func ProcessPhysics(delta : float):
	super(delta);
	staminaSpent += mcc.staminaStat.Spend(mcc.traits.chargeStaminaCost * delta);
	mcc.GetPhysics().DecelerateTopDown(delta, mcc.traits.chargeDeceleration);
	mcc.velocity.y = move_toward(mcc.velocity.y, 0, mcc.traits.chargeDeceleration * delta)
	mcc.move_and_slide();
	pass;
