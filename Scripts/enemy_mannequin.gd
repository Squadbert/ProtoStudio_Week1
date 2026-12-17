extends CharacterBody3D

@export var headEmote: String
@export var armsEmote: String
@onready var animationPlayer = $AnimationPlayer
var armIsUp: bool = false
var numberOfAnimationSequencesPlayed: int = 0
var isPlayerNearby: bool = false
var playerChar:Player

func _ready() -> void:
	$EmoteEvent.setHeadEmote(headEmote)
	$EmoteEvent.setArmsEmote(armsEmote)

func _process(_delta: float) -> void:
	if isPlayerNearby:
		velocity = Vector3.ZERO
		rotation.y = atan2((playerChar.global_position.x - global_position.x), 
			(playerChar.global_position.z - global_position.z))

func waveSequence():
	numberOfAnimationSequencesPlayed += 1
	var sequenceNum = numberOfAnimationSequencesPlayed
	
	animationPlayer.play("wave_raiseHand")
	await animationPlayer.animation_finished
	armIsUp = true
	if sequenceNum != numberOfAnimationSequencesPlayed:
		return
	
	for i in range(5):
		animationPlayer.play("wave_wave")
		await animationPlayer.animation_finished
		if sequenceNum != numberOfAnimationSequencesPlayed:
			return
	
	animationPlayer.play("wave_lowerHand")
	await animationPlayer.animation_finished
	armIsUp = false
	
	$EmoteEvent.hasFinishedChecking = true

func _on_emote_event_player_nearby(player:Player) -> void:
	playerChar = player
	isPlayerNearby = true
	waveSequence()

func _on_emote_event_player_left(_player: Player) -> void:
	isPlayerNearby = false
	playerChar = null
	numberOfAnimationSequencesPlayed += 1
	if armIsUp:
		animationPlayer.play("wave_lowerHand")
	else:
		animationPlayer.play("RESET")

func _on_emote_event_emoted_incorrectly() -> void:
	numberOfAnimationSequencesPlayed += 1
	animationPlayer.play("RESET")
	print("Emoted incorrectly :(")
	#$EmoteEvent.writtenToLabel = TextManager.removeText($EmoteEvent.writtenToLabel)
	$EmoteEvent.hasFinishedChecking = true
