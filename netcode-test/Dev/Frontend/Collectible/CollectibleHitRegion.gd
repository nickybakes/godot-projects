extends HitRegion
class_name CollectibleHitRegion

@export var collectible : Collectible;

func _physics_process(delta: float) -> void:
	UpdateFilteredBalls();
	if(ballsInsideThisRegion.size() > 0):
		collectible.PossibleCollector(ballsInsideThisRegion[0]);
