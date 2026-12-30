extends Node
class_name CollectibleManager

@export var collectiblePrefabUID : String;
@export var collectiblesToPool : int = 10;

@export_category("Gameplay")
@export var initialCollectibleAmount = 3;
@export var collectibleLimit = 10;
@export var collectibleSpawnTime = 10;

var collectibles : Array[Collectible] = [];
var collectibleSpawnTimer : float = 0.0;
var collectibleSpawnTimeScale : float = 1.0;
var initialAmountSpawned : bool = false;
var enabledCollectibles : Array[Collectible] = [];

func SpawnInitialPool():
	var spawnParams = {"position": Vector3(0, -99999, 0)}
	for i in collectiblesToPool:
		GameNetManager.GameNet.netObjectManager.SpawnNetObject(collectiblePrefabUID, spawnParams, true);
	pass;
	
func AddNewCollectible(collectible : Collectible):
	collectibles.push_back(collectible);
	if(!initialAmountSpawned):
		EnableCollectible(collectible);
		if(collectibles.size() >= initialCollectibleAmount):
			initialAmountSpawned = true;
	pass;

func DestroyAllCollectibles():
	for collectible in collectibles:
		GameNetManager.GameNet.netObjectManager.DestroyNetObject(collectible.id);
	pass;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(Network.IsHost()):
		collectibleSpawnTimer += delta;
		if(collectibleSpawnTimer >= collectibleSpawnTime * collectibleSpawnTimeScale):
			collectibleSpawnTimer = 0.0;
			if(enabledCollectibles.size() < collectibleLimit):
				var collectible = GetInactiveCollectible(collectibles);
				if(collectible != null):
					EnableCollectible(collectible);

func CollectibleCollected(collectible : Collectible):
	collectible.spawnPoint.SetVacant();
	enabledCollectibles.erase(collectible);

func EnableCollectible(collectible : Collectible):
	if(GameSceneSetup.GSS.availableCollectibleSpawnPoints.size() == 0):
		return;
	var spawnPoint : CollectibleSpawnPoint = GameSceneSetup.GSS.availableCollectibleSpawnPoints.pick_random();
	spawnPoint.occupied = true;
	GameSceneSetup.GSS.availableCollectibleSpawnPoints.erase(spawnPoint);
	enabledCollectibles.push_back(collectible);
	collectible.spawnPoint = spawnPoint;
	collectible.position = spawnPoint.global_position;
	collectible.collector = -1;
	collectible.Enable();
	pass;

func GetInactiveCollectible(collectibles : Array[Collectible]) -> Collectible:
	for c in collectibles:
		if(c.enabled == false && c.timeDisabled >= c.cooldownTime):
			return c;
			
	return null;
