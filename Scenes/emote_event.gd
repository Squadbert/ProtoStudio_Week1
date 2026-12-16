extends Node3D

@export var headEmote: String
@export var armsEmote: String
var player: CharacterBody3D
var lenienceTimer: float
var emotedCorrectly: bool = false
var checkForCorrectEmotions: bool = false
var hasFinishedChecking: bool = false

signal player_nearby()
signal emoted_incorrectly()

func _ready() -> void:
	$UI/Label.text = headEmote.to_upper() + "\nAND\n" + armsEmote.to_upper()

func _process(delta: float) -> void:
	if !player || hasFinishedChecking:
		$UI/Label.visible = false
		return
	if checkForCorrectEmotions:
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

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is Player:
		$UI/Label.visible = true
		player = body
		emotedCorrectly = false
		player_nearby.emit()
		lenienceTimer = 5.0

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body is Player:
		$UI/Label.visible = false
		player = null
		lenienceTimer = 5.0

func checkIfRightEmotes():
	var actionArray:Array[String] = player.convertActionsToString()
	if actionArray.has(headEmote) && actionArray.has(armsEmote):
		return true
	return false
