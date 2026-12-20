@abstract class_name ModularCharacterController extends CharacterBody3D;

@export var statesParent : Node;

@export var velocityZeroThreshold : float = .01;
@export var speedZeroThreshold : float = .01;

@abstract func SetupStates();
@abstract func GetDefaultState() -> MCCState;
@abstract func GetDefaultPhysics() -> MCCPhysics;
@abstract func GetState(index : int) -> MCCState;
@abstract func GetTotalStates() -> int;
@abstract func CalculateRequestedMoveDirection(delta : float);
@abstract func DoStateTransition(nextState : MCCState, params : Dictionary = {});
@abstract func DoStateTransitionByIndex(nextStateIndex : int);
@abstract func GetTraits() -> MCCTraits;
@abstract func GetPhysics() -> MCCPhysics;

func ForceSetState(stateCodeName : String, params : Dictionary = {}):
	for i in GetTotalStates():
		if(GetState(i).codeName == stateCodeName):
			DoStateTransition(GetState(i), params);
			return;

var updatePhysics := true;
var updateVisuals := true;

var currentPhysics : MCCPhysics;
var inputDevice : InputDevice;

var velocityX : float;
var velocityY : float;
var velocityZ : float;
var requestedMoveDirection : Vector3;
var topDownVelocity : Vector2;
var currentTopDownSpeed : float;
var currentSpeed : float;
var realSpeed : float;
var realVelocity : Vector3 = Vector3.ZERO;
var currentTopDownDirection : Vector2;
var currentTopDownDirection3D : Vector3 = Vector3.ZERO;
var currentFacingDirection : Vector3 = Vector3.FORWARD;
var currentFacingDirection2D : Vector2 = Vector2.UP;
var lastNonZeroTopDownDirection3D : Vector3 = Vector3.FORWARD;
var lastNonZeroTopDownDirection2D : Vector2 = Vector2.UP;
var currentDirection : Vector3;

var prevPosition : Vector3;

func MoveToGround(iterations : int = 20):
	for i in iterations:
		velocity = Vector3.DOWN * 10;
		move_and_collide(velocity);
		velocity = Vector3.ZERO;

func CalculateBasicStats(delta : float):
	CalculateRequestedMoveDirection(delta);
	
	for i in 3:
		if(abs(velocity[i]) < velocityZeroThreshold):
			velocity[i] = 0.0;
	
	if(updatePhysics):
		realVelocity = get_real_velocity();
	else:	
		realVelocity = (global_position - prevPosition)/delta;
		
	for i in 3:
		if(abs(realVelocity[i]) < velocityZeroThreshold):
			realVelocity[i] = 0.0;
		
	realSpeed = realVelocity.length();
	if(realSpeed < speedZeroThreshold):
		realSpeed = 0;
	currentSpeed = velocity.length();
	if(currentSpeed < speedZeroThreshold):
		currentSpeed = 0;
		
	velocityX = velocity.x;
	velocityY = velocity.y;
	velocityZ = velocity.z;
	
	
	if(is_zero_approx(currentSpeed)):
		currentDirection = Vector3.ZERO;
		currentSpeed = 0;
	else:
		currentDirection = velocity/currentSpeed;

		
	topDownVelocity = Vector2(velocity.x, velocity.z);
	currentTopDownSpeed = topDownVelocity.length();

	if(is_zero_approx(currentTopDownSpeed)):
		currentTopDownDirection = Vector2.ZERO;
		currentTopDownSpeed = 0;
	else:
		currentTopDownDirection = topDownVelocity/currentTopDownSpeed;
		
	currentTopDownDirection3D.x = currentTopDownDirection.x;
	currentTopDownDirection3D.z = currentTopDownDirection.y;
	
	if(currentSpeed != 0):
		if(currentTopDownSpeed != 0):
			lastNonZeroTopDownDirection3D.x = currentTopDownDirection3D.x;
			lastNonZeroTopDownDirection3D.z = currentTopDownDirection3D.z;
			currentFacingDirection = currentDirection;
		else:
			currentFacingDirection.x = 0;
			currentFacingDirection.y = currentDirection.y;
			currentFacingDirection.z = 0;
			currentFacingDirection = currentFacingDirection.normalized();
	else:
		currentFacingDirection.x = lastNonZeroTopDownDirection3D.x;
		currentFacingDirection.y = 0;
		currentFacingDirection.z = lastNonZeroTopDownDirection3D.z;
		currentFacingDirection = currentFacingDirection.normalized();
		
	currentFacingDirection2D.x = currentFacingDirection.x;
	currentFacingDirection2D.y = currentFacingDirection.z;
	
	lastNonZeroTopDownDirection2D.x = lastNonZeroTopDownDirection3D.x;
	lastNonZeroTopDownDirection2D.y = lastNonZeroTopDownDirection3D.z;
	
	prevPosition = global_position;
