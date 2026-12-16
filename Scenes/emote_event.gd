extends Node3D

var headEmote: String
var armsEmote: String
var player: CharacterBody3D
var lenienceTimer: float
var emotedCorrectly: bool = false
var checkForCorrectEmotions: bool = false
var hasFinishedChecking: bool = false
var textTimer: float = 3.0
var displayGood: bool = false
var writtenToLabel: int = -1

signal player_nearby(player:Player)
signal player_left(player:Player)
signal emoted_incorrectly()

func _process(delta: float) -> void:
	if !player || hasFinishedChecking:
		if writtenToLabel != -1:
			displayGoodText(delta)
		return
	elif checkForCorrectEmotions:
		if checkIfRightEmotes():
			print("Emoted correctly :)")
		else:
			if !emotedCorrectly:
				emotedCorrectly = true
				emoted_incorrectly.emit()
	elif lenienceTimer > 0.0:
		print("Lenience")
		lenienceTimer -= delta
	elif lenienceTimer <= 0.0 && !checkForCorrectEmotions:
		checkForCorrectEmotions = true

func setHeadEmote(emote:String):
	headEmote = emote

func setArmsEmote(emote:String):
	armsEmote = emote

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is Player:
		if !hasFinishedChecking:
			var stringToAdd = ""
			if headEmote != "" && armsEmote != "":
				stringToAdd = headEmote.to_upper() + "\nAND\n" + armsEmote.to_upper()
			else:
				stringToAdd = headEmote.to_upper() + armsEmote.to_upper()
			writtenToLabel = TextManager.addText(stringToAdd)
			player = body
			emotedCorrectly = false
			player_nearby.emit(player)
			lenienceTimer = 5.0

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body is Player:
		if !hasFinishedChecking:
			TextManager.removeText(writtenToLabel)
			player_left.emit(player)
			player = null
			lenienceTimer = 5.0

func checkIfRightEmotes():
	var actionArray:Array = player.convertActionsToString()
	actionArray = actionArray.map(func(x): return x.to_lower())
	if actionArray.has(headEmote.to_lower()) && actionArray.has(armsEmote.to_lower()):
		return true
	return false

func displayGoodText(delta: float):
	if textTimer > 0.0:
		writtenToLabel = TextManager.addText("GOOD", writtenToLabel)
		textTimer -= delta
	elif textTimer <= 0.0:
		writtenToLabel = TextManager.removeText(writtenToLabel)
