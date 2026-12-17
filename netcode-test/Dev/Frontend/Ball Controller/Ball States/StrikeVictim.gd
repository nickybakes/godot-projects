extends BallState
class_name StrikeVictim

func StartStateVisuals(params : Dictionary = {}):
	if(mcc.strikePrioritied):
		mcc.visuals.ShowStrikePriorityMessage();
		
	mcc.visuals.ballHubElement.trackerLine.heartbeat = mcc.visuals.profile.trackerLineStrikeHeartbeat;
	mcc.visuals.ballHubElement.trackerLine.alphaMultiply = mcc.visuals.profile.trackerLineStrikeAlphaMultiply;
	
	CameraManager.CM.shaker.Shake(mcc.visuals.profile.strikeCameraShake);

		
	mcc.strikePrioritied = false;

func StartStatePhysics(params : Dictionary = {}):
	super(params);
	mcc.invulnStat.Add(1.0);
	mcc.strikeCooldown.Restart();
	mcc.deflectCooldown.Restart();
	mcc.stickyBounceCooldown.Restart();
	
func ExitStatePhysics():
	super();
	mcc.stickyBounceCooldown.Restart();
	
func ProcessPhysics(delta : float):
	super(delta);
	mcc.GetPhysics().Gravity(delta);
	mcc.GetPhysics().MoveAndCollide(delta);
	mcc.GetPhysics().DecelerateTopDown(delta, mcc.traits.strikeVictimDeceleration);
	mcc.GetPhysics().CheckDeflectRegion(delta);
