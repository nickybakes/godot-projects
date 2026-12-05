extends Interaction
class_name ICollectAttempt

var activator : int;
var collectible : int;

var alreadyActivated : bool = false;

func _init(params : Dictionary) -> void:
	SetParams(params);
	pass;

func SetParams(params : Dictionary):
	super(params);
	if(params.has('activator')):
		activator = params['activator'];
	if(params.has('collectible')):
		collectible = params['collectible'];

func GetParams() -> Dictionary:
	return super().merged({"activator": activator, 'collectible' : collectible});

func Evaluate():
	if(alreadyActivated):
		return;
		
	for interactionCheck in InteractionManager.Manager.loggedInteractions:
		if(interactionCheck is ICollectAttempt && interactionCheck != self):
			var possibleEarlier = interactionCheck as ICollectAttempt;
			if(!possibleEarlier.alreadyActivated):
				if(collectible == possibleEarlier.collectible):
					if(GetLifeTime() < possibleEarlier.GetLifeTime()):
						alreadyActivated = true;
						return;
	
	if(GetLifeTime() > InteractionManager.Manager.traits.collectBuffer):
		alreadyActivated = true;
		
		if(!GameNetManager.GameNet.netObjectManager.netObjects.has(collectible)):
			return;
			
		var collectibleObject = GameNetManager.GameNet.netObjectManager.netObjects[collectible] as Collectible;
		
		collectibleObject.CollectedPhysics(activator);
