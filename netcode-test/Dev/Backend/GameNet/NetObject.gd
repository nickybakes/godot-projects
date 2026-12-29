extends MultiplayerSynchronizer
class_name NetObject

var originalNetObjectPath : String;
var spawnParams : Dictionary;
var isDummy : bool;
var id : int;
var ownerId : int;

var syncedIds : Array[int] = [];
var spawned : bool;

signal OwnerChanged(oldOwner : int, newOwner : int);

func Spawn(_id : int, _ownerId : int, _spawnParams : Dictionary, _originalNetObjectPath : String):
	id = _id;
	spawnParams = _spawnParams;
	originalNetObjectPath = _originalNetObjectPath;
	SetOwner(_ownerId);
	DoSpawnParams();
	spawned = true;
	
func SetOwner(newOwnerId : int):
	var ownerChanged = ownerId != 0;
	var oldOwner = ownerId;
	ownerId = newOwnerId;
	set_multiplayer_authority(ownerId);
	isDummy = newOwnerId != Network.myId;
	if(!isDummy):
		public_visibility = false;
	else:
		GameNetManager.GameNet.netObjectManager.rpc_id(ownerId, "ConfirmSpawnNetObject", id, Network.myId)
	
	if(ownerChanged):
		OwnerChanged.emit(oldOwner, newOwnerId);

func OwnerDisconnected():
	pass;

func GetSpawnParams() -> Dictionary:
	return spawnParams;

func DoSpawnParams():
	pass;
