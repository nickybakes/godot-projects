extends BallState
class_name Jump

func ExitStatePhysics():
	if(mcc.staminaStat.percent < mcc.traits.jumpStaminaCooldownThreshold):
		mcc.jumpCooldown.Restart(mcc.traits.jumpStaminaCooldownMultiplier);
	else:
		mcc.jumpCooldown.Restart();
	
func StartStateVisuals(params : Dictionary = {}):
	super(params);
	mcc.visuals.StartJukeVisual();

func StartStatePhysics(params : Dictionary = {}):
	super(params);
	mcc.GetPhysics().BounceVelocity(mcc.currentDirection, mcc.currentSpeed, mcc.traits.jukeBounceTraits);
	mcc.velocity.y = mcc.traits.jumpForce;
	mcc.staminaStat.Spend(mcc.traits.jumpInitialStaminaCost);
	mcc.invulnStat.Add(mcc.traits.jukeInvulnTime);
	mcc.autoAimCooldown = 0;
	

func ProcessPhysics(delta : float):
	super(delta);
	mcc.velocity.y += mcc.traits.jumpHover * delta;
	mcc.staminaStat.Spend(mcc.traits.jumpHoverStaminaCost * delta);
	mcc.GetPhysics().Gravity(delta);
	mcc.GetPhysics().MoveAndCollide(delta);
	mcc.GetPhysics().DecelerateTopDown(delta);
	mcc.GetPhysics().MovementControl(delta);
	
