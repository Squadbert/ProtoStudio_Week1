extends CharacterBody3D

@export_enum("Smile", "Frown", "Scowl", "Cry") var headEmote:String = "Smile"
@export_enum("Wave", "Raise", "Extend", "Shrug") var armsEmote:String = "Wave"
@export var overrideCollisionScale: float = -1.0
@export var wander: bool = false
@onready var animationPlayer = $AnimationPlayer
var armIsUp: bool = false
var numberOfAnimationSequencesPlayed: int = 0
var isPlayerNearby: bool = false
var playerChar:Player
var wanderTime:float = 2.5
var wanderDirection:Vector3
var rng = RandomNumberGenerator.new()

func _ready() -> void:
	if overrideCollisionScale > 0.0:
		$EmoteEvent.scale = Vector3(overrideCollisionScale,overrideCollisionScale,overrideCollisionScale)
	$EmoteEvent.setHeadEmote(headEmote)
	$EmoteEvent.setArmsEmote(armsEmote)

func _process(_delta: float) -> void:
	if isPlayerNearby:
		velocity = Vector3.ZERO
		rotation.y = atan2((playerChar.global_position.x - global_position.x), 
			(playerChar.global_position.z - global_position.z))

func _physics_process(delta: float) -> void:
	if wander && !isPlayerNearby:
		if wanderTime < -1.0:
			wanderDirection = Vector3((rng.randf_range(-1, 1)), 0, (rng.randf_range(-1, 1)))
			velocity = wanderDirection.normalized()
			rotation.y = atan2(velocity.x, velocity.z)
			wanderTime = 2.5
		elif wanderTime < 0.0 && wanderTime > -1.0:
			velocity = Vector3.ZERO
		
		wanderTime -= delta
	
	move_and_slide()

func waveSequence():
	numberOfAnimationSequencesPlayed += 1
	var sequenceNum = numberOfAnimationSequencesPlayed
	
	animationPlayer.play("wave_raiseHand")
	await animationPlayer.animation_finished
	armIsUp = true
	if sequenceNum != numberOfAnimationSequencesPlayed:
		return
	
	for i in range(3):
		animationPlayer.play("wave_wave")
		await animationPlayer.animation_finished
		if sequenceNum != numberOfAnimationSequencesPlayed:
			return
	
	animationPlayer.play("wave_lowerHand")
	await animationPlayer.animation_finished
	armIsUp = false
	
	$EmoteEvent.hasFinishedChecking = true
	GameManager.decreaseNumPeopleWatching()

func _on_emote_event_player_nearby(player:Player) -> void:
	if !$EmoteEvent.hasFinishedChecking:
		GameManager.increaseNumPeopleWatching()
	playerChar = player
	isPlayerNearby = true
	waveSequence()

func _on_emote_event_player_left(_player: Player) -> void:
	if !$EmoteEvent.hasFinishedChecking:
		GameManager.decreaseNumPeopleWatching()
	isPlayerNearby = false
	playerChar = null
	numberOfAnimationSequencesPlayed += 1
	if armIsUp:
		animationPlayer.play("wave_lowerHand")
	else:
		animationPlayer.play("RESET")

func _on_emote_event_emoted_incorrectly() -> void:
	numberOfAnimationSequencesPlayed += 1
	GameManager.upsetSomeone()
	animationPlayer.play("RESET")
	print("Emoted incorrectly :(")
	#$EmoteEvent.writtenToLabel = TextManager.removeText($EmoteEvent.writtenToLabel)
	GameManager.decreaseNumPeopleWatching()
	$EmoteEvent.hasFinishedChecking = true
