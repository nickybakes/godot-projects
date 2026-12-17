extends Area3D
class_name HitRegion

@export var ballController : BallMCC;

@export var filterOutInvulnerableBalls : bool;
@export var filterOutNonOwnedBalls : bool;

@export var angleScaleForSort : float = 5.0;

@export var speedScale : Curve;
@export var electricScale : Curve;

var unfilteredBallsInside : Array[BallMCC];

var ballsInsideThisRegion : Array[BallMCC];
var numBallsInside : int;

var sortedBallsInsideThisRegion : Array[BallMCC];

func _ready() -> void:
	unfilteredBallsInside = [];
	ballsInsideThisRegion = [];
	numBallsInside = 0;
	
func ScaleRegion(speed : float, electric : float) -> float:
	var newScale = speedScale.sample(speed) * electricScale.sample(electric);
	scale = Vector3.ONE * newScale;
	return newScale;
	
func GetOrderedBalls(maxNumberOfBalls : int):
	pass;
	
	
func SortByDistanceAndDirection(direction : Vector3) -> Array[BallMCC]:
	var orderedList: Array[BallMCC] = [];
	var unorderedScores : Array[Dictionary] = [];
	
	for i in ballsInsideThisRegion.size():
		var ball = ballsInsideThisRegion[i];
		var angle = direction.dot(ballController.global_position.direction_to(ball.global_position));
		var distance = ballController.global_position.distance_to(ball.global_position);
		var score = distance - (angle * angleScaleForSort);
		unorderedScores.push_back({"score" : score, "index" : i});
		
	while(unorderedScores.size() > 0):
		var smallestScore = INT64_MAX;
		var indexInUnorderedScores = 0;
		for i in unorderedScores.size():
			if(unorderedScores[i].score < smallestScore):
				smallestScore = unorderedScores[i].score;
				indexInUnorderedScores = i;
		orderedList.push_back(ballsInsideThisRegion[unorderedScores[indexInUnorderedScores].index]);
		unorderedScores.remove_at(indexInUnorderedScores);
	
	sortedBallsInsideThisRegion = orderedList;
	return orderedList;
	pass;


func OnBallEnteredThis(area : Area3D):
	if(ballController && !ballController.updatePhysics):
		return;
		
	if(area is not HitBox):
		return;
		
	var hitbox = area as HitBox;
	
	if(ballController && hitbox.ballController.playerNumber == ballController.playerNumber):
		return;
	
	unfilteredBallsInside.push_back(hitbox.ballController);
	UpdateFilteredBalls();

func OnBallExitedThis(area : Area3D):
	if(ballController && !ballController.updatePhysics):
		return;
		
	if(area is not HitBox):
		return;
		
	var hitbox = area as HitBox;
	
	if(ballController && hitbox.ballController.playerNumber == ballController.playerNumber):
		return;
		
	unfilteredBallsInside.erase(hitbox.ballController);
	UpdateFilteredBalls();
	
func _physics_process(delta: float) -> void:
	UpdateFilteredBalls();

func UpdateFilteredBalls():
	ballsInsideThisRegion = unfilteredBallsInside.duplicate();
	for ball in unfilteredBallsInside:
		if(!ball.interactive):
			ballsInsideThisRegion.erase(ball);
		elif(filterOutInvulnerableBalls && ball.invulnStat.value > 0):
			ballsInsideThisRegion.erase(ball);
		elif(filterOutNonOwnedBalls && !ball.updatePhysics):
			ballsInsideThisRegion.erase(ball);
	
	numBallsInside = ballsInsideThisRegion.size();
	pass;
