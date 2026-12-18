extends BallState
class_name Roll

func ProcessPhysics(delta : float):
	mcc.GetPhysics().ProcessPhysics(delta);
	
	if(mcc.GetPhysics().onSurface):
		var electricAdd = mcc.traits.electricBuildUpBySpeed.sample(mcc.realSpeed);
		mcc.electricStat.Add(electricAdd * delta);
	super(delta);
