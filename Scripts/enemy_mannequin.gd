extends Node3D

@onready var animationPlayer = $AnimationPlayer
var armIsUp: bool = false
var numberOfAnimationSequencesPlayed: int = 0

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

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

func _on_emote_event_player_nearby() -> void:
	waveSequence()

func _on_emote_event_emoted_incorrectly() -> void:
	numberOfAnimationSequencesPlayed += 1
	animationPlayer.play("RESET")
	print("Emoted incorrectly :(")
	
	$EmoteEvent.hasFinishedChecking = true
