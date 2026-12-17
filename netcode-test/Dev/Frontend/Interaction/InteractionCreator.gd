class_name InteractionCreator

static func NewBasic() -> Dictionary:
	return {"timeStamp": NetTime.clock, "latency": NetTime.clockLatency, "ownerId" : Network.myId};
	pass;
	
static func NewStrikeAttempt(activatorController : BallMCC, victimControllers : Array[BallMCC]) -> IStrikeAttempt:
	var victimNumbers : Array[int] = [];
	var directionsFromVictims : Array[Vector3] = [];
	
	for victim in victimControllers:
		victimNumbers.push_back(victim.playerNumber);
		directionsFromVictims.push_back((activatorController.global_position - victim.global_position).normalized())
		
	var interaction : IStrikeAttempt = IStrikeAttempt.new(NewBasic());
	interaction.type = 'strikeAttempt';
	interaction.activator = activatorController.playerNumber;
	interaction.victims = victimNumbers;
	interaction.directionsFromVictims = directionsFromVictims;
	interaction.activatorSpeed = activatorController.currentSpeed;
	interaction.activatorElectric = activatorController.electricStat.value;
	
	return interaction;
	pass;
	
static func NewSlamAttempt(activatorController : BallMCC, victimControllers : Array[BallMCC], slamScale : float) -> ISlamAttempt:
	var victimNumbers : Array[int] = [];
	var directionsFromVictims : Array[Vector3] = [];
	
	for victim in victimControllers:
		victimNumbers.push_back(victim.playerNumber);
		directionsFromVictims.push_back((activatorController.global_position - victim.global_position).normalized())
		
	var interaction : ISlamAttempt = ISlamAttempt.new(NewBasic());
	interaction.type = 'slamAttempt';
	interaction.activator = activatorController.playerNumber;
	interaction.victims = victimNumbers;
	interaction.directionsFromVictims = directionsFromVictims;
	interaction.slamPosition = activatorController.GetPhysics().slamPosition;
	interaction.slamRotation = activatorController.GetPhysics().slamRotation;
	interaction.slamSpeed = activatorController.GetPhysics().slamSpeed;
	interaction.slamScale = slamScale;
	interaction.activatorElectric = activatorController.electricStat.value;
	
	return interaction;
	pass;
	
static func NewGrabAttempt(activatorController : BallMCC, victimControllers : Array[BallMCC], _angleOffset : float) -> IGrabAttempt:
	var victimNumbers : Array[int] = [];
	
	for victim in victimControllers:
		victimNumbers.push_back(victim.playerNumber);
		
	var interaction : IGrabAttempt = IGrabAttempt.new(NewBasic());
	interaction.type = 'grabAttempt';
	interaction.activator = activatorController.playerNumber;
	interaction.victims = victimNumbers;
	interaction.activatorSpeed = activatorController.currentSpeed;
	interaction.activatorElectric = activatorController.electricStat.value;
	interaction.angleOffset = _angleOffset;
	
	return interaction;
	pass;

static func NewCollectAttempt(activatorController : BallMCC, collectible : Collectible) -> ICollectAttempt:
	var interaction : ICollectAttempt = ICollectAttempt.new(NewBasic());
	interaction.type = 'collectAttempt';
	interaction.activator = activatorController.playerNumber;
	interaction.collectible = collectible.id;
	
	return interaction;
	pass;
