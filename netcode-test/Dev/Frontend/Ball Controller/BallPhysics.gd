extends MCCPhysics
class_name BallPhysics

var mcc : BallMCC;

const MAX_ANGLE = PI * .5;
var onSurface := false;
var onFloor := false;
var slideHitWall := false;

var collision : KinematicCollision3D;
var currentSurfaceNormal := Vector3.UP;
var collisionDotProduct : float;
var collisionReflection : Vector3;
var collisionPosition : Vector3;

var isDeflect : bool;
var isStrikeAttempt : bool;

var canBasicBounce : bool = true;
var basicBounceSpeed : float;

var isBasicBounce : bool;
var isStickyBounce : bool;
var isSlam : bool;

var basicBounceNormal : Vector3;
var basicBounceVelocity : Vector3;
var slamVelocity : Vector3;
var slamPosition : Vector3;
var slamRotation : Vector3;
var slamNormal : Vector3;
var slamReflection : Vector3;
var slamSpeed : float;

var timeSinceBasicBounce : float = 5.0;

func MoveAndCollide(delta : float):
	isBasicBounce = false;
	isSlam = false;
	isStickyBounce = false;
	slideHitWall = false;
	var collided = mcc.move_and_slide();
	onFloor = false;
	if(collided):
		collision = mcc.get_last_slide_collision();
		
		for colIndex in collision.get_collision_count():
			if(collision.get_normal(colIndex).y >= mcc.traits.floorMinNormalY):
				onFloor = true;
				break;
					
		mcc.slamRegion.rotation.z = -collision.get_normal().x * MAX_ANGLE;
		mcc.slamRegion.rotation.x = collision.get_normal().z * MAX_ANGLE;
		slamRotation = mcc.slamRegion.rotation;
		
		var multiCollisionDot = 0;
		if(mcc.get_slide_collision_count() > 1):
			multiCollisionDot = mcc.get_slide_collision(0).get_normal().dot( mcc.get_slide_collision(1).get_normal());
			multiCollisionDot = abs(multiCollisionDot);
			if(multiCollisionDot < mcc.traits.wallMaxDotProduct):
				slideHitWall = true;
		
		if(collision.get_normal() != currentSurfaceNormal || !onSurface):
			currentSurfaceNormal = collision.get_normal();
			collisionDotProduct = abs(mcc.currentDirection.dot(collision.get_normal()));
			collisionReflection = mcc.currentDirection.bounce(collision.get_normal());
			collisionPosition = collision.get_position(0);
			
			if(collisionDotProduct > mcc.traits.slamMinDotProduct && mcc.currentSpeed >= mcc.traits.slamRequiredMinSpeed):
				timeSinceBasicBounce = 0.0;
				mcc.autoAimCooldown = 0;
				isSlam = true;
				slamVelocity = mcc.velocity;
				slamPosition = collisionPosition;
				slamNormal = currentSurfaceNormal;
				slamReflection = collisionReflection;
				slamSpeed = mcc.currentSpeed;
				pass;
				
			if(canBasicBounce && collisionDotProduct >= mcc.traits.basicBounceMinDotProduct && mcc.currentSpeed >= mcc.traits.basicBounceRequiredMinSpeed):
				basicBounceSpeed = mcc.currentSpeed;
				if(mcc.currentSpeed > mcc.traits.stickyBounceRequiredMinSpeed):
					isStickyBounce = true;
				basicBounceNormal = currentSurfaceNormal;
				if(mcc.blocking):
					BounceVelocity(collisionReflection, mcc.currentSpeed, mcc.traits.basicBounceWhileBlockingTraits);
				else:
					BounceVelocity(collisionReflection, mcc.currentSpeed, mcc.traits.basicBounceTraits);
				timeSinceBasicBounce = 0.0;
				mcc.autoAimCooldown = 0;
				isBasicBounce = true;
		
		if(!isBasicBounce && !isSlam):
			mcc.velocity = mcc.velocity.slide(collision.get_normal());
			if(slideHitWall && mcc.currentSpeed < mcc.traits.wallMaxRequiredSpeed && collisionDotProduct < mcc.traits.basicBounceMinDotProduct):
				var newSpeed = mcc.velocity.length();
				if(newSpeed > 0):
					var newDir = mcc.velocity / newSpeed;
					BounceVelocitySpecific(newDir, newSpeed, 0, 10, 1, 1);
	
	onSurface = collided;
	pass;
	
func ResetSurface():
	onSurface = false;
	collision = null;
	currentSurfaceNormal = Vector3.UP;
	collisionDotProduct = 0;
	collisionReflection = Vector3.ZERO;

func ProcessPhysics(delta : float, params : Dictionary = {}):
	Gravity(delta);
	MoveAndCollide(delta);
	DecelerateTopDown(delta);
	MovementControl(delta);
	CheckStrikeRegion(delta);
	CheckDeflectRegion(delta);
	AutoAim(delta);
	pass;
	
func GetSteepness() -> float:
	if(onSurface):
		return collision.get_angle() / MAX_ANGLE;
	else:
		return 0.0;

func Gravity(delta : float):
	if(onSurface):
		mcc.velocity.y -= mcc.traits.gravity * delta * GetSteepness();
	else:
		if(mcc.velocity.y > 0):
			mcc.velocity.y -= mcc.traits.gravity * delta
		else:
			mcc.velocity.y -= mcc.traits.gravity * mcc.traits.gravityFallMultiplier * delta
			

func DecelerateTopDown(delta : float, deceleration : float = mcc.traits.deceleration):
	mcc.velocity.x = move_toward(mcc.velocity.x, 0, deceleration * delta);
	mcc.velocity.z = move_toward(mcc.velocity.z, 0, deceleration * delta);
	
func _physics_process(delta: float) -> void:
	timeSinceBasicBounce += delta;
	
func CheckDeflectRegion(delta : float) -> void:
	isDeflect = false;
	
	if(mcc.deflectRegion.numBallsInside >= 1):
		isDeflect = true;
	pass;
	
	
func CheckStrikeRegion(delta : float) -> void:
	isStrikeAttempt = false;
	
	if(mcc.strikeRegion.numBallsInside >= 1):
		if(mcc.currentSpeed >= mcc.traits.minRequiredStrikeSpeed):
			isStrikeAttempt = true;
	pass;
	
	
func AutoAim(delta : float) -> void:
	var orderedBalls : Array[BallMCC] = mcc.autoAimRegion.SortByDistanceAndDirection(mcc.currentFacingDirection);
	
	var aimPower = mcc.traits.autoAimPowerBySpeedCurve.sample(mcc.currentSpeed) * mcc.traits.autoAimCooldown.sample(mcc.autoAimCooldown);
	
	if(orderedBalls.size() > 0 && aimPower > 0):
		var targetBall = orderedBalls[0];
		TurnVelocityTowardsTarget(targetBall.global_position, aimPower, delta);
		pass;

func MovementControl(delta : float, moveSpeed : float = mcc.traits.moveSpeed, moveControl : float = mcc.traits.moveControl):
	var controlSurfacePower = 1.0 - (GetSteepness() * mcc.traits.moveControlSteepnessFactor);
	var basicBounceControlDamp = mcc.traits.basicBounceMoveControlCooldown.sample(timeSinceBasicBounce);
	
	moveControl = moveControl * basicBounceControlDamp * mcc.moveCooldown;
	
	if mcc.requestedMoveDirection:
		if(mcc.currentTopDownSpeed > mcc.traits.overSpeedThreshold):
			var topDownDirection := mcc.currentTopDownDirection3D;
			var normalizedRequestedDirection = mcc.requestedMoveDirection.normalized();

			var angle = topDownDirection.signed_angle_to(normalizedRequestedDirection, Vector3.UP);
			
			var newVel = mcc.velocity.rotated(Vector3.UP, angle * delta * mcc.traits.overSpeedLimitDirectionalControl * basicBounceControlDamp);
			mcc.velocity = newVel;
			moveControl = mcc.traits.overSpeedMoveControl;
			moveSpeed = mcc.currentTopDownSpeed;
			moveSpeed = move_toward(moveSpeed, mcc.traits.moveSpeed, mcc.traits.overSpeedDeceleration * delta);
			pass;
		
		mcc.velocity.x = move_toward(mcc.velocity.x, mcc.requestedMoveDirection.x * moveSpeed, moveControl * controlSurfacePower * delta);
		mcc.velocity.z = move_toward(mcc.velocity.z, mcc.requestedMoveDirection.z * moveSpeed, moveControl * controlSurfacePower * delta);
	

func TurnVelocityTowardsTarget(target : Vector3, turnPower : float, delta : float):
	if(is_zero_approx(mcc.currentSpeed)):
		return;
		
	var directionToTarget : Vector3 = mcc.global_position.direction_to(target);
	var angleTo = mcc.currentDirection.angle_to(directionToTarget);
	var weight = (turnPower * delta)/angleTo;
	var newDirection = mcc.currentDirection.slerp(directionToTarget, weight);
	mcc.velocity = newDirection * mcc.currentSpeed;
	pass;
	
	
func BounceVelocity(newDirection : Vector3, speed : float, bounceTraits : BallBounceTraits):
	BounceVelocitySpecific(newDirection, speed, bounceTraits.minBounceSpeed, bounceTraits.maxBounceSpeed, bounceTraits.topDownSpeedScalar, bounceTraits.verticalSpeedScalar);
	pass;

func BounceVerlocityLerpTraits(newDirection : Vector3, speed : float, bounceA : BallBounceTraits, bounceB : BallBounceTraits, t : float):
	var minBounceSpeed = lerp(bounceA.minBounceSpeed, bounceB.minBounceSpeed, t);
	var maxBounceSpeed = lerp(bounceA.maxBounceSpeed, bounceB.maxBounceSpeed, t);
	var topDownSpeedScalar = lerp(bounceA.topDownSpeedScalar, bounceB.topDownSpeedScalar, t);
	var verticalSpeedScalar = lerp(bounceA.verticalSpeedScalar, bounceB.verticalSpeedScalar, t);
	BounceVelocitySpecific(newDirection, speed, minBounceSpeed, maxBounceSpeed, topDownSpeedScalar, verticalSpeedScalar);
	
func BounceVelocitySpecific(newDirection : Vector3, speed : float, minBounceSpeed : float, maxBounceSpeed : float, topDownSpeedScalar : float, verticalSpeedScalar : float):
	var newVelocity = newDirection;
	newVelocity *= max(minBounceSpeed, min(maxBounceSpeed, speed));
	var velocityScalar = Vector3(topDownSpeedScalar, verticalSpeedScalar, topDownSpeedScalar);
	mcc.velocity = newVelocity * velocityScalar;
	pass;
	
	
	
