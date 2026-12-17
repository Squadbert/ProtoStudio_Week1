extends Node
var numUpsetPeople:int = 0
var gameCanEnd:bool = false

func setGameCanEnd(canEnd:bool):
	gameCanEnd = canEnd

func getGameCanEnd() -> bool:
	return gameCanEnd

func upsetSomeone():
	numUpsetPeople += 1
