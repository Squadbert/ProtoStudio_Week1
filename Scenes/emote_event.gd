extends Node3D

@export var headEmote: String
@export var armsEmote: String
var player: CharacterBody3D
var lenienceTimer: float = 5.0

func _process(delta: float) -> void:
	if player && lenienceTimer <= 0.0:
		if checkIfRightEmotes():
			print("Emoted correctly :)")
		else:
			print("Emoted incorrectly :(")
	if lenienceTimer > 0.0:
		print("Lenience")
		lenienceTimer -= delta

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is Player:
		player = body

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body is Player:
		player = null

func checkIfRightEmotes():
	var actionArray:Array[String] = player.convertActionsToString()
	if actionArray.has(headEmote) && actionArray.has(armsEmote):
		return true
	return false
