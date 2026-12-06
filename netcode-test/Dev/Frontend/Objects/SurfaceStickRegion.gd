extends TriggerRegion
class_name SurfaceStickRegion

@export var maxYVel : float = 5.0;
			
func EnterFilteredTrigger(ball : BallMCC):
	if(ball.velocity.y > maxYVel && ball.currentState is not Jump && ball.jumpCooldown.IsCooledDown()):
		var ratio = ball.velocity.y / maxYVel;
		#ratio  *= .9;
		#print(ratio);
		ball.velocity.y = min(maxYVel, ball.velocity.y);
		ball.velocity.x *= ratio;
		ball.velocity.z *= ratio;
	pass;
	
