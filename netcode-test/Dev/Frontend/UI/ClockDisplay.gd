extends Control
class_name ClockDisplay

@export var container : Control;
@export var minuteLabel : Label;
@export var secondLabel : Label;

@export var bigCountdownContainer : Control;
@export var bigCountdownLabel : Label;
@export var bigCountdownAnimator : AnimationPlayer;
@export var bigCountdownThreshold : int = 5;

var prevTime : float = 999999;

func DisplayTime(time : float):
	if(time < 1):
		return;
		
	if(time <= (bigCountdownThreshold + 1)):
		bigCountdownContainer.visible = true;
		container.visible = false;
		bigCountdownLabel.text = "%02d" % (time);
		if((time as int) != (prevTime as int)):
			bigCountdownAnimator.play('count');
			pass;
		pass;
	else:
		bigCountdownContainer.visible = false;
		container.visible = true;
		var min = floor(time/60.0);
		var sec = time - (min * 60);
		minuteLabel.text = "%02d" % min;
		secondLabel.text = "%02d" % sec;
	prevTime = time;
