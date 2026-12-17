extends Interaction
class_name ISlamAttempt

var activator : int;
var victims : Array[int];
var directionsFromVictims : Array[Vector3];
var activatorElectric : float;

var slamPosition : Vector3;
var slamRotation : Vector3;
var slamSpeed : float;
var slamScale : float;

var alreadyActivated : bool = false;

var firstEvalDone : bool = false;

func _init(params : Dictionary) -> void:
	SetParams(params);
	pass;

func SetParams(params : Dictionary):
	super(params);
	if(params.has('activator')):
		activator = params['activator'];
	if(params.has('victims')):
		victims = params['victims'];
	if(params.has('directionsFromVictims')):
		directionsFromVictims = params['directionsFromVictims'];
	if(params.has('activatorElectric')):
		activatorElectric = params['activatorElectric'];
		
	if(params.has('slamPosition')):
		slamPosition = params['slamPosition'];
	if(params.has('slamRotation')):
		slamRotation = params['slamRotation'];
	if(params.has('slamSpeed')):
		slamSpeed = params['slamSpeed'];
	if(params.has('slamScale')):
		slamScale = params['slamScale'];
		

func GetParams() -> Dictionary:
	return super().merged({"activator": activator, 'victims' : victims, 'directionsFromVictims' : directionsFromVictims, 'activatorElectric' : activatorElectric, "slamPosition": slamPosition, "slamRotation": slamRotation, "slamSpeed": slamSpeed, "slamScale": slamScale});

func Evaluate():
	if(alreadyActivated):
		return;
		
	for interactionCheck in InteractionManager.Manager.loggedInteractions:
		if(interactionCheck is IGrabAttempt && interactionCheck != self):
			var possibleGrab = interactionCheck as IGrabAttempt;
			if(activator != possibleGrab.activator):
				if(victims.has(possibleGrab.activator)):
					if(!possibleGrab.alreadyActivated):
						possibleGrab.slammed = true;
						possibleGrab.StopGrabVictimVisual();
						
	
	if(!firstEvalDone):
		firstEvalDone = true;
		PlaySlamVFX();
	
	if(GetLifeTime() > InteractionManager.Manager.traits.strikeBuffer):
		alreadyActivated = true;
			
		var activatorController = GameManager.Manager.balls[activator].ballController;
			
		for i in victims.size():
			var victimController = GameManager.Manager.balls[victims[i]].ballController;
				
			if(victimController.updatePhysics):
				if(victimController.blocking || victimController.blockBuffer > 0):
					victimController.BlockDamageFromSlam(activatorController, slamSpeed, activatorElectric);
					victimController.GetPhysics().BounceVelocity(-directionsFromVictims[i], slamSpeed, victimController.traits.slamBlockerBounceTraits);
					pass;
				elif(victimController.invulnStat.value == 0):
					victimController.TakeDamageFromSlam(activatorController, slamSpeed, activatorElectric);
					victimController.ForceSetState("strikeVictim");
					victimController.GetPhysics().BounceVelocity(-directionsFromVictims[i], slamSpeed, victimController.traits.slamVictimBounceTraits);
					pass;

func PlaySlamVFX():
	var activatorController = GameManager.Manager.balls[activator].ballController;
	var transform = Transform3D();
	transform.basis = Basis.from_euler(slamRotation).scaled(Vector3.ONE * slamScale);
	transform.origin = slamPosition;
	VFXManager.Manager.Play('slam', transform);
