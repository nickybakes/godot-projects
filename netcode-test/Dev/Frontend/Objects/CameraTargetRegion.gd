extends TriggerRegion
class_name CameraTargetRegion

@export var cameraTarget : CameraTarget;
@export var setStrength : float = 1.0;
@export var baseStrength : float = 0.0;
@export var additive : bool;
			
func EnterFilteredTrigger(ball : BallMCC):
	if(numBallsInside == 1 || (prevFilteredBalls.size() == 0)):
		if(additive):
			cameraTarget.goalStrength += setStrength;
		else:
			cameraTarget.goalStrength = setStrength;
		pass;
	pass;
	
func ExitFilteredTrigger(ball : BallMCC):
	if(numBallsInside == 0):
		if(additive):
			cameraTarget.goalStrength -= setStrength;
		else:
			cameraTarget.goalStrength = baseStrength;
		pass;
