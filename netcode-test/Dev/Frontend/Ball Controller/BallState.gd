@abstract class_name BallState extends MCCState

var mcc : BallMCC;

func GetMCC() -> BallMCC:
	return mcc;
	
func StartStatePhysics(params : Dictionary = {}):
	super(params);
	mcc.GetPhysics().canBasicBounce = true;
	mcc.GetPhysics().isSlam = false;
	mcc.GetPhysics().isStickyBounce = false;
	mcc.GetPhysics().isBasicBounce = false;
	pass;

func ProcessPhysics(delta : float):
	mcc.staminaStat.Process(delta);
	mcc.healthStat.Process(delta, GameManager.Manager.GetHealthRegenScalar(), GameManager.Manager.GetHealthRegenCooldownScalar());
	mcc.electricStat.Process(delta);
	mcc.invulnStat.Process(delta);
	super(delta);
	
func ProcessVisuals(delta : float):
	mcc.visuals.RollBall(mcc.realSpeed, delta);
	if(mcc.realSpeed > mcc.visuals.profile.pitchFaceMinSpeed):
		mcc.visuals.PitchBall(mcc.currentDirection.y * (PI * .5), delta);
	
	if(mcc.realSpeed > mcc.visuals.profile.spinFaceMinSpeed):
		mcc.visuals.SpinFaceDirection(mcc.lastNonZeroTopDownDirection2D);	
		
	mcc.visuals.SpeedStretch(mcc.realSpeed);
	if(mcc.IsStriking()):
		mcc.visuals.StartStrikeVisual();
	else:
		mcc.visuals.StopStrikeVisual();
	
	super(delta);
