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

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				var group = get_groups()
				for potentialGroup in group:
					if str(potentialGroup).begins_with("_"):
						group.erase(potentialGroup)
				if group.size() != 1:
					print("Buttons should only belong to 1 group.")
					return
				var sameGroupButtons = get_tree().get_nodes_in_group(group[0])
				for button in sameGroupButtons:
					button.endTimer()
				beginTimer()
			MOUSE_BUTTON_RIGHT:
				endTimer()
