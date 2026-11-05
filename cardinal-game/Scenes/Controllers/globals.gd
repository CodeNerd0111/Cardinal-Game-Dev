extends Node

var AREA_WIDTH = 3456
var AREA_HEIGHT = 1944

enum GAME_MODES {
	TIMED = 0
}

enum GAME_STATES {
	TITLE,
	LOBBY,
	PLAYING,
	LOADING
}

var state: GAME_STATES

var game_time: float
