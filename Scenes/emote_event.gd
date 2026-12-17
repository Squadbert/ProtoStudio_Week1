extends Node3D

var headEmote: String
var armsEmote: String
var player: CharacterBody3D
var lenienceTimer: float
var emotedCorrectly: bool = false
var checkForCorrectEmotions: bool = false
var hasFinishedChecking: bool = false
var textTimer: float = 3.0
var displayGood: bool = true
var badText:String = ""
var writtenToLabel: int = -1

signal player_nearby(player:Player)
signal player_left(player:Player)
signal emoted_incorrectly()

func _ready() -> void:
	var rng = RandomNumberGenerator.new()
	var randomEntry = rng.randi_range(0, 4)
	var badTextArray:Array[String] = ["BAD", 
		"THEY DON'T\nLIKE YOU", 
		"YOU FAILED\nTO APPEASE",
		"YOU DIDN'T\nDO WHAT\nTHEY WANTED",
		"KEEP YOUR\nHEAD DOWN"]
	badText = badTextArray[randomEntry]

func _process(delta: float) -> void:
	if !player || hasFinishedChecking:
		if writtenToLabel != -1 && displayGood:
			displayGoodText(delta, "GOOD")
		elif writtenToLabel != -1 && !displayGood:
			displayBadText(delta, badText)
		return
	elif checkForCorrectEmotions:
		if checkIfRightEmotes():
			pass
			#print("Emoted correctly :)")
		else:
			if !emotedCorrectly:
				emotedCorrectly = true
				displayGood = false
				emoted_incorrectly.emit()
	elif lenienceTimer > 0.0:
		#print("Lenience")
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
			lenienceTimer = 4.0

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body is Player:
		if !hasFinishedChecking:
			TextManager.removeText(writtenToLabel)
			player_left.emit(player)
			player = null
			lenienceTimer = 4.0

func checkIfRightEmotes():
	var actionArray:Array = player.convertActionsToString()
	actionArray = actionArray.map(func(x): return x.to_lower())
	if actionArray.has(headEmote.to_lower()) && actionArray.has(armsEmote.to_lower()):
		return true
	return false

func displayGoodText(delta: float, text:String):
	if textTimer > 0.0:
		writtenToLabel = TextManager.addText(text, writtenToLabel)
		textTimer -= delta
	elif textTimer <= 0.0:
		writtenToLabel = TextManager.removeText(writtenToLabel)
		
func displayBadText(delta: float, text:String):
	if text != "[WRITTEN]":
		writtenToLabel = TextManager.addText(text, writtenToLabel)
		text = "[WRITTEN]"
	if textTimer > 0.0:
		textTimer -= delta
	elif textTimer <= 0.0:
		writtenToLabel = TextManager.removeText(writtenToLabel)
