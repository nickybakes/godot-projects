extends Interaction
class_name IGrabAttempt

var activator : int;
var victims : Array[int];
var activatorSpeed : float;
var activatorElectric : float;
var angleOffset : float;

var alreadyActivated : bool = false;
var outPrioritied : bool = false;
var slammed : bool = false;
var striker : int = -1;

var firstEvalDone : bool = false;

var clashVictims : Array[int] = [];

func _init(params : Dictionary) -> void:
	SetParams(params);
	pass;

func SetParams(params : Dictionary):
	super(params);
	if(params.has('activator')):
		activator = params['activator'];
	if(params.has('victims')):
		victims = params['victims'];
	if(params.has('activatorSpeed')):
		activatorSpeed = params['activatorSpeed'];
	if(params.has('activatorElectric')):
		activatorElectric = params['activatorElectric'];
	if(params.has('angleOffset')):
		angleOffset = params['angleOffset'];

func GetParams() -> Dictionary:
	return super().merged({"activator": activator, 'victims' : victims, 'activatorSpeed' : activatorSpeed, 'activatorElectric' : activatorElectric, 'angleOffset' : angleOffset});

func Evaluate():
	if(alreadyActivated):
		return;
		
	for interactionCheck in InteractionManager.Manager.loggedInteractions:
		if(interactionCheck is IGrabAttempt && interactionCheck != self):
			var possibleClash = interactionCheck as IGrabAttempt;
			if(activator != possibleClash.activator):
				if(possibleClash.victims.has(activator) && victims.has(possibleClash.activator)):
					if(!possibleClash.alreadyActivated):
						if(!clashVictims.has(activator)):
							clashVictims.push_back(activator);
						if(!clashVictims.has(possibleClash.activator)):
							clashVictims.push_back(possibleClash.activator);
							
	for victim in clashVictims:
		if(GameManager.Manager.balls[victim].ballController.updatePhysics):
			GameManager.Manager.balls[victim].ballController.clash = true;
			
	if(outPrioritied || slammed):
		GameManager.Manager.balls[activator].ballController.clash = false;
		
	if(!firstEvalDone):
		firstEvalDone = true;
		StartGrabVictimVisual();
				
	
	if(GetLifeTime() > InteractionManager.Manager.traits.grabBuffer):
		alreadyActivated = true;
		StopGrabVictimVisual();
		if(clashVictims.size() > 0):
			for clashVictim in clashVictims:
				var victimController = GameManager.Manager.balls[clashVictim].ballController;
				
				if(victimController.updatePhysics && victimController.currentState.codeName != "clash"):
					victimController.ForceSetState("clash");
					pass;
			return;
			
		if(outPrioritied || slammed):
			return;
		
		var activatorController = GameManager.Manager.balls[activator].ballController;
		var actualVictims : Array[BallMCC] = [];
			
		for i in victims.size():
			if(!clashVictims.has(victims[i])):
				var victimController = GameManager.Manager.balls[victims[i]].ballController;
				if(victimController.invulnStat.value > 0):
					continue;
					
				if(victimController.updateVisuals):
					if(victimController.blocking):
						victimController.visuals.ShowUnblockableMessage();
						pass;
					pass;	
					
				actualVictims.push_back(victimController);
				
				victimController.grabParent = activatorController;
				victimController.grabParentElectric = activatorElectric;
				victimController.grabVictimIndex = i;
				victimController.grabVictimTotal = victims.size();
				victimController.grabVictimAngleOffset = angleOffset;
				if(victimController.updatePhysics):
					victimController.ForceSetState("grabVictim");
					pass;
				pass;
		
		if(actualVictims.size() == 0):
			return;	
				
		if(activatorController.updatePhysics):
			activatorController.grabVictims = actualVictims;
			activatorController.ForceSetState("grabSuccess");

func StartGrabVictimVisual():
	if(clashVictims.size() > 0 || outPrioritied || slammed):
		return;
	for i in victims.size():
		var victimController = GameManager.Manager.balls[victims[i]].ballController;
		if(victimController.invulnStat.value == 0):
			victimController.visuals.StartGrabVictimVisual(activator);
	pass;
	
func StopGrabVictimVisual():
	for i in victims.size():
		var victimController = GameManager.Manager.balls[victims[i]].ballController;
		victimController.visuals.StopGrabVictimVisual(activator);
	pass;
	
	
	
	
	
	
	
	
	
	
	
	
	
	
