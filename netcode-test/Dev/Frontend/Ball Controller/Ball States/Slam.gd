extends BallState
class_name Slam

var victims : Array[BallMCC];

var subState : SubState;

var slamScale : float;

func StartStatePhysics(params : Dictionary = {}):
	super(params);
	
	subState = SubState.new([mcc.traits.slamCheckDelay, mcc.traits.slamCheckDuration]);
	mcc.GetPhysics().canBasicBounce = false;
	mcc.GetPhysics().isSlam = false;
	mcc.GetPhysics().isStickyBounce = false;
	mcc.velocity = mcc.GetPhysics().slamVelocity;
	slamScale = mcc.slamRegion.ScaleRegion(mcc.GetPhysics().slamSpeed, mcc.electricStat.value);
	mcc.deflectCooldown.Restart();
	pass;

func ExitStatePhysics():
	super();
	mcc.slamCooldown.Restart();
	mcc.deflectCooldown.Restart();
	var phys : BallPhysics = mcc.GetPhysics();
	phys.BounceVelocity(phys.slamReflection, phys.slamSpeed, mcc.traits.slamBounceTraits);
	mcc.slamRegion.ScaleRegion(0, 0);
	mcc.slamIgnore = [];
	

func StartStateVisuals(params : Dictionary = {}):
	super(params);
	CameraManager.CM.shaker.Shake(mcc.visuals.profile.slamCameraShake);
	mcc.visuals.StopStrikeVisual(); 
	mcc.visuals.StartSlamVisual();
	mcc.visuals.PitchBall(((1.0 - mcc.GetPhysics().slamNormal.y) * (PI * .5)), 1.0);
	mcc.visuals.SpinFaceDirection(-mcc.lastNonZeroTopDownDirection2D);

func ExitStateVisuals():
	super();
	mcc.visuals.StopSlamVisual();
	
func ProcessVisuals(delta : float):
	pass;

func ProcessPhysics(delta : float):
	super(delta);
	
	var startNewStep : bool = subState.Update(delta);
	match(subState.currentIndex):
		1:
			for i in mcc.slamRegion.ballsInsideThisRegion.size():
				var hitBall = mcc.slamRegion.ballsInsideThisRegion[i];
				if(!victims.has(hitBall) && victims.size() < mcc.traits.maxNumOfSlammedBalls && !mcc.slamIgnore.has(hitBall)):
					victims.push_back(hitBall);
			pass;
		2:
			if(startNewStep):
				InteractionManager.Manager.SendInteraction(InteractionCreator.NewSlamAttempt(mcc, victims, slamScale));
			pass;
