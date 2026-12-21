extends GameModeController
class_name TrainingGMC

var doDamage : bool = false;

func _ready() -> void:
	if(LobbyManager.Lobby):
		SetGameModeRules();
		GameManager.Manager.GameModeRulesAreSet();
		
func SetGameModeRules():
	if(LobbyManager.Lobby):
		GameManager.Manager.infiniteLives = true;
		doDamage = LobbyManager.Lobby.matchOptions[Enums.MatchOption.DoDamage];


func GetDamageScale() -> float:
	if(doDamage):
		return 1.0;
	else:
		return 0.0;
