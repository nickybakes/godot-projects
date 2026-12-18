extends MultiplayerSpawner

enum NetworkType{
	ENET,
	STEAM
}

const PRE_GAME_NET_MANAGER_01 = preload("uid://colj8jicr5etf");

var networkType := NetworkType.ENET;

var currentLobby : Lobby;
var purposefulDisconnect := false;
var netTime : NetTime;

var myId : int;

var serverConnectionError;

signal HostSuccess()
signal ConnectionFailed(message : String)
signal ConnectionAccepted()
signal Connecting()
signal Disconnected()
signal LogMessage(message : String);
#signal game_ended()
#signal game_error(what : String)
#signal game_log(what : String)

static func IsHost() -> bool:
	return Network.currentLobby && Network.currentLobby.isHost;

func Log(message):
	LogMessage.emit(str(message));
	
func LogStr(...args):
	var newString = "";
	for val in args:
		newString += str(val);
	LogMessage.emit(newString);

func _ready():
	multiplayer.connected_to_server.connect(OnConnectionToServerSucceeded)
	multiplayer.connection_failed.connect(OnConnectionToServerFailed)
	multiplayer.server_disconnected.connect(OnServerDisconnected)
	multiplayer.peer_connected.connect(OnPeerConnectedToMe);
	multiplayer.peer_disconnected.connect(OnPeerDisconnectedFromMe);
	
func OnConnectionToServerSucceeded():
	myId = multiplayer.get_unique_id();
	Log("OnConnectionToServerSucceeded");
	rpc_id(1, "RequestConnectionToHost", myId, AccountManager.myAccountId);
	purposefulDisconnect = false;
	pass;
	
func OnHostSuccess():
	currentLobby.connecting = false;
	myId = 1;
	SpawnGameNetManager();
	setUpTime();
	NewConnection(1, AccountManager.myAccountId);
	HostSuccess.emit();
	purposefulDisconnect = false;
	
func OnHostFailure():
	OnConnectionToServerFailed();
	ConnectionFailed.emit("Could not start host.");
	
func OnConnectionToServerFailed():
	CloseMultiplayer();
	pass;
	
func OnServerDisconnected():
	Disconnected.emit();
	if(!purposefulDisconnect):
		ConnectionFailed.emit("Server disconnected!");
	CloseMultiplayer();
	pass;
	
func OnPeerConnectedToMe(id : int):
	#Log("OnPeerConnectedToMe");
	pass;
	
func OnPeerDisconnectedFromMe(id : int):
	Log(str("Disconnect from ", id));
	currentLobby.OnPeerDisconnect(id);
	#if(currentLobby.isHost)
	pass;
	
func GetPing() -> int:
	if(netTime == null):
		return 0;
	else:
		return netTime.latency;
		
func TimeOut():
	OnConnectionToServerFailed();
	ConnectionFailed.emit("No connection found, timed out.");
	pass;
	
func DisconnectFromServer():
	purposefulDisconnect = true;
	Disconnected.emit();
	CloseMultiplayer();
	
func CancelConnecting():
	Log("Connection canceled");
	CloseMultiplayer();
	
func CloseMultiplayer():
	currentLobby.LeaveLobby();
	if(multiplayer.multiplayer_peer != null):
		multiplayer.multiplayer_peer.close();
	multiplayer.multiplayer_peer = null;
	Log("Multiplayer closed");
	if(netTime != null):
		netTime.queue_free();
	netTime = null;
	currentLobby = null;
	DestroyGameNetManager();
	purposefulDisconnect = false;
	
func SpawnGameNetManager():
	var gameNetManager = PRE_GAME_NET_MANAGER_01.instantiate();
	add_child(gameNetManager);
	
func DestroyGameNetManager():
	if(GameNetManager.GameNet != null):
		GameNetManager.GameNet.queue_free();

## Lobby management functions.
@rpc("call_remote", "any_peer")
func RequestConnectionToHost(id : int, accountId : int):
	Log(str("Connection requested with id ", id));
#	TODO: Do any checks that may refuse a connection;
	var result = currentLobby.OnConnectionRequest(id);
	if(result):
		NewConnection(id, accountId);
		rpc("NewConnection", id, accountId);
		rpc_id(id, "OnHostAcceptsConnection", currentLobby.GetConnectionIds(), currentLobby.GetAccountIds());
	else:
		rpc_id(id, "OnHostDeclinesConnection");
	pass;

@rpc("call_remote", "authority")
func OnHostAcceptsConnection(connectionIds : Array, accountIds : Array):
	setUpTime();
	SyncConnections(connectionIds, accountIds);
	currentLobby.connecting = false;
	SpawnGameNetManager();
	ConnectionAccepted.emit();
	pass;
	
@rpc("call_remote", "authority")
func OnHostDeclinesConnection():
	ConnectionFailed.emit("Connection declined by host.");
	CloseMultiplayer();
	pass;
	
func SyncConnections(connectionIds : Array, accountIds : Array):
	for i in connectionIds.size():
		currentLobby.AddNewConnection(connectionIds[i], accountIds[i]);
	pass;
	
@rpc("call_remote", "authority")
func NewConnection(connectionId : int, accountId : int):
	currentLobby.AddNewConnection(connectionId, accountId);
	pass;
	
#region Lobbies

func HostLobby(netType : NetworkType):
	match(netType):
		NetworkType.ENET:
			currentLobby = ENetLobby.new();
		NetworkType.STEAM:
			currentLobby = SteamLobby.new();
	currentLobby.HostLobby();
			
func JoinLobby(netType : NetworkType):
	match(netType):
		NetworkType.ENET:
			currentLobby = ENetLobby.new();
		NetworkType.STEAM:
			currentLobby = SteamLobby.new();
	currentLobby.JoinLobby();

#endregion
	
func _process(dt : float):
	if(currentLobby != null):
		currentLobby.Update(dt);	
	
	
##region Steam Peer Management
#func create_steam_socket():
	#var peer = SteamMultiplayerPeer.new()
	#multiplayer.multiplayer_peer.create_host(0, [])
	#multiplayer.set_multiplayer_peer(peer)
	#rpc_id(1, "register_player_connection");
#
#func connect_steam_socket(steam_id : int):
	#var peer = SteamMultiplayerPeer.new()
	#peer.create_client(steam_id, 0)
	#multiplayer.set_multiplayer_peer(peer)
##endregion
	
#region Time

func setUpTime():
	netTime = NetTime.new();
	add_child(netTime);
	pass;

@rpc("call_local", "any_peer")
func fetchServerTime(clientTicksMsec : int):
	var id = multiplayer.get_remote_sender_id();
	rpc_id(id, "receiveServerTime", Time.get_ticks_msec(), clientTicksMsec);

@rpc("call_local", "any_peer")
func receiveServerTime(serverTicksMsec : int, clientTicksMsec : int):
	netTime.receiveServerTime(serverTicksMsec, clientTicksMsec);
	
@rpc("call_local", "any_peer")
func determineLatency(clientTicksMsec : int):
	var id = multiplayer.get_remote_sender_id();
	rpc_id(id, "receiveLatency", clientTicksMsec);
	
@rpc("call_local", "any_peer")
func receiveLatency(clientTicksMsec : int):
	netTime.receiveLatency(clientTicksMsec);

#endregion
