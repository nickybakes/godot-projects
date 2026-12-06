extends TriggerRegion
class_name BoostRegion

@export var target : Node3D;
@export var speed : float = 20;

			
func EnterFilteredTrigger(ball : BallMCC):
	var direction : Vector3 = global_position.direction_to(target.global_position);
	ball.GetPhysics().BounceVelocitySpecific(direction, speed, speed, speed, 1.0, 1.0);
	pass;
	
