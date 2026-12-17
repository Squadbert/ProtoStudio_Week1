extends Node
var numPeopleWatching:int = 0
var numUpsetPeople:int = 0
var gameCanEnd:bool = false

func setGameCanEnd(canEnd:bool):
	gameCanEnd = canEnd

func getGameCanEnd() -> bool:
	return gameCanEnd

func upsetSomeone():
	numUpsetPeople += 1

func increaseNumPeopleWatching():
	numPeopleWatching += 1

func decreaseNumPeopleWatching():
	numPeopleWatching -= 1

func getNumPeopleWatching() -> int:
	return numPeopleWatching
