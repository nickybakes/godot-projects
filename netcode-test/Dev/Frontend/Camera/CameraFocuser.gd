extends Node3D
class_name CameraFocuser

@export var cameraRotation : Node3D;

@export var mapCenter : Node3D;
@export var mapMax : Node3D;
@export var mapMin : Node3D;

@export var camMax : Node3D;
@export var camMin : Node3D;

@export var radiusMultiplier : Vector3 = Vector3(1.0, 1.667, 1.0);

@export var heightOffsetTransitionTime : float = 2.5;
#
#@export var minHeightOffsetForX : Curve;
#@export var minHeightOffsetForZ : Curve;

@export var zoomSizeCurve : Curve;
@export var heightOffsetByZoomCurve : Curve;
@export var heightOffsetByTotalStrengthCurve : Curve;
@export var singleTargetHeightOffset : float;

var mapSize : Vector3;
var mapTopDownRatio : float;
var mapRadius : float;

var targets : Array[CameraTarget];
var areas : Array[CameraArea];
var currentHeightOffset : float = 0.0;


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	targets = [];
	areas = [];
	mapSize = abs(mapMax.global_position - mapMin.global_position);
	mapTopDownRatio = mapSize.x / mapSize.z;
	mapRadius = mapSize.length();
	pass # Replace with function body.


func AddTarget(target : CameraTarget):
	targets.push_back(target);
	
func AddArea(area : CameraArea):
	areas.push_back(area);

func _process(delta: float) -> void:
	
	var actualBoundsMin = Vector3.ONE * 9999999;
	var actualBoundsMax = Vector3.ONE * -9999999;
	
	var totalStrength : float = 0.0;
	
	for target in targets:
		var strength = target.GetStrength();
		if(strength >= 1.0):
			var position = target.GetPosition();
			actualBoundsMin = actualBoundsMin.min(position);
			actualBoundsMax = actualBoundsMax.max(position);
		pass;
	pass
	
	var actualCenter = lerp(actualBoundsMin, actualBoundsMax, .5);
	
	var biasedBoundsMin = Vector3.ONE * 9999999;
	var biasedBoundsMax = Vector3.ONE * -9999999;
	for target in targets:
		var strength = target.GetStrength();
		totalStrength += strength;
		var position : Vector3 = lerp(actualCenter, target.GetPosition(), strength);
		biasedBoundsMin = biasedBoundsMin.min(position);
		biasedBoundsMax = biasedBoundsMax.max(position);
		pass;
	pass
	
	var biasedCenter = lerp(biasedBoundsMin, biasedBoundsMax, .5);
	var boundsSize : Vector3 = abs(biasedBoundsMax - biasedBoundsMin);
	boundsSize *= radiusMultiplier;
	var radius = boundsSize.length();
	
	biasedCenter.x = clamp(biasedCenter.x, camMin.global_position.x, camMax.global_position.x);
	biasedCenter.z = clamp(biasedCenter.z, camMin.global_position.z, camMax.global_position.z);
	
	#var normalizedX = (biasedCenter.x - camMin.global_position.x)/abs(camMin.global_position.x - camMax.global_position.x);
	#var normalizedZ = (biasedCenter.z - camMin.global_position.z)/abs(camMin.global_position.z - camMax.global_position.z);
	
	var camMinHeight = camMin.global_position.y;
	var newAreaHeightOffset : float = 0.0;
	
	for area in areas:
		if(area.PointInsideArea(biasedCenter)):
			newAreaHeightOffset = area.minHeightOffset;
			pass;
		#area.UpdateHeightOffset(delta, area.PointInsideArea(biasedCenter));
		#newAreaHeightOffset += area.currentHeightOffset;
	
	currentHeightOffset = move_toward(currentHeightOffset, newAreaHeightOffset, heightOffsetTransitionTime * delta);		
	camMinHeight += currentHeightOffset;
	#var camMinHeight = camMin.global_position.y + minHeightOffsetForX.sample(normalizedX) + minHeightOffsetForZ.sample(normalizedZ);
	biasedCenter.y = clamp(biasedCenter.y, camMinHeight, camMax.global_position.y);
	
	var finalPos = Vector3(biasedCenter.x, biasedCenter.y, biasedCenter.z);
	var radiusPercentage = radius / mapRadius;
	
	var zoom = zoomSizeCurve.sample(radiusPercentage);
	
	position.z = zoom;
	var heightOffset = heightOffsetByZoomCurve.sample(radiusPercentage);
	heightOffset = lerp(singleTargetHeightOffset, heightOffset, heightOffsetByTotalStrengthCurve.sample(totalStrength));
	#heightOffset += boundsSize.z * depthHeightOffsetMultiplier;
	finalPos.y += heightOffset;
	
	cameraRotation.position = lerp(cameraRotation.position, finalPos, .5);
