extends BallState
class_name Bounce

var bounceTimeLimit : float;
var velocityHolder : Vector3;

func StartStatePhysics(params : Dictionary = {}):
	super(params);
	mcc.deflectCooldown.Restart();
	mcc.stickyBounceCooldown.Restart();
	velocityHolder = mcc.velocity;
	mcc.velocity = mcc.GetPhysics().basicBounceNormal;
	bounceTimeLimit = mcc.traits.basicBounceStickTimeForSpeed.sample(mcc.GetPhysics().basicBounceSpeed);
	pass;
	
func ExitStatePhysics():
	super();
	mcc.deflectCooldown.Restart();
	mcc.stickyBounceCooldown.Restart();
	mcc.velocity = velocityHolder;

func StartStateVisuals(params : Dictionary = {}):
	super(params);
	mcc.visuals.StopStrikeVisual(); 
	mcc.visuals.StartSlamVisual();

func ExitStateVisuals():
	super();
	mcc.visuals.StopSlamVisual();
	
func ProcessVisuals(delta : float):
	mcc.visuals.PitchBall(((1.0 - mcc.velocity.y) * (PI * .5)), 1.0);
	mcc.visuals.SpinFaceDirection(-mcc.lastNonZeroTopDownDirection2D);
	pass;
