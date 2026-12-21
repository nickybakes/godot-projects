class_name Enums

enum InputAction
{
	Join,
	Jump,
	Leave,
	StartGame,
	Charge,
	Block,
	EndGame,
	Grab,
	ToggleInvert,
	CycleColorNext,
	CycleColorPrev,
}

enum Map
{
	Arena_01,
	Arena_01_Lg,
	Random = 9999,
}

enum GameMode
{
	Lives,
	Timed,
	BattleRoyale,
	Spotlight,
	Training,
	Random = 9999,
}

enum MatchOption
{
	Map,
	GameMode,
	InfiniteLives,
	NumLives,
	TimeLength,
	InfiniteScore,
	ScoreLimit,
	InfiniteTime,
	DoDamage,
}

enum DamageType
{
	Strike,
	Grab,
	Slam
}
