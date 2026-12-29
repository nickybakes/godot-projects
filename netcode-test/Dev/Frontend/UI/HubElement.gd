extends Control
class_name HubElement

var id : int;
var hasBeenSetup : bool;
var parentHub : Hub;

func Setup(id : int, hub : Hub, params := {}):
	self.id = id;
	parentHub = hub;
	hasBeenSetup = true;
	pass;
