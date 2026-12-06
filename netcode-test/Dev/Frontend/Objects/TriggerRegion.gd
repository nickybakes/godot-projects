extends HitRegion
class_name TriggerRegion

var prevFilteredBalls : Array[BallMCC] = [];

func _physics_process(delta: float) -> void:
	UpdateFilteredBalls();
	for prevBall in prevFilteredBalls:
		if(!ballsInsideThisRegion.has(prevBall)):
			ExitFilteredTrigger(prevBall);
			
	for currBall in ballsInsideThisRegion:
		if(!prevFilteredBalls.has(currBall)):
			EnterFilteredTrigger(currBall);
			
	prevFilteredBalls = ballsInsideThisRegion.duplicate();
	
			
func EnterFilteredTrigger(ball : BallMCC):
	pass;
	
func ExitFilteredTrigger(ball : BallMCC):
	pass;
