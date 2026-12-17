extends BallState
class_name Launch

func StartStatePhysics(params : Dictionary = {}):
	super(params);
	mcc.velocity = params['direction'] * params['speed'];
	mcc.GetPhysics().ResetSurface();
	pass;
	#mcc.visuals.StartChargeVisual();
