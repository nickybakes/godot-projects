@icon("res://Editor/Icons/ProgressBar.svg")

extends Node
class_name StatRefill

var value : float;
var cooldown : float;

var percent : float;
var percentHundred : int;

@export_range(0.0, 1.0, .01) var startingPercent : float = 0;
@export var minValue : float = 0;
@export var maxValue : float = 3;
@export var fillSpeed : float = 1;
@export var overMaxValue : float = 3;
@export var overMaxDecaySpeed : float = 1;
@export var cooldownPerValueSpent : float = 1;
@export var cooldownForHittingMinValue : float = 1;
@export var cooldownMax : float = 10;

func _ready() -> void:
	Reset();
	
func Reset() -> void:
	value = lerp(minValue, maxValue, startingPercent);
	CalcPercent();

func Process(delta : float, fillSpeedScalar : float = 1.0, cooldownSpeedScalar : float = 1.0):
	cooldown = move_toward(cooldown, 0, delta * cooldownSpeedScalar);
	if(cooldown == 0 && value <= maxValue):
		value = move_toward(value, maxValue, fillSpeed * delta * fillSpeedScalar);
	elif(value > maxValue):
		value = move_toward(value, maxValue, overMaxDecaySpeed * delta);
		
		
	CalcPercent();
	
	pass;

func Spend(amount : float) -> float:
	var prevValue = value;
	value = move_toward(value, minValue, amount);
	value = min(value, overMaxValue);
	var difference = max(prevValue - value, 0.0);
	cooldown = move_toward(cooldown, cooldownMax, difference * cooldownPerValueSpent);
	if(value == minValue && difference != 0):
		cooldown = move_toward(cooldown, cooldownMax, cooldownForHittingMinValue);
	
	CalcPercent();
	
	return difference;

func CalcPercent():
	percent = (value - minValue)/maxValue;
	percentHundred = (percent * 100.0) as int;
