extends Button

@export var cooldown: bool
@export var cooldownTime: float
var startTimer: bool = false
var cooldownTimeInternal: float

func _ready() -> void:
	$ProgressBar.max_value = cooldownTime
	$ProgressBar.value = cooldownTime
	cooldownTimeInternal = cooldownTime

func _process(delta: float) -> void:
	if startTimer:
		if cooldownTimeInternal <= 0.0:
			endTimer()
			return
		cooldownTimeInternal -= delta
		$ProgressBar.value = cooldownTimeInternal

func _on_pressed() -> void:
	beginTimer()

func beginTimer():
	if cooldown:
		startTimer = true
		$ProgressBar.visible = true
		$ProgressBar.value = cooldownTime
		cooldownTimeInternal = cooldownTime

func endTimer():
	if cooldown:
		startTimer = false
		$ProgressBar.visible = false
		$ProgressBar.value = cooldownTime
		cooldownTimeInternal = cooldownTime
