extends Button
class_name ActionButton

@export var cooldown: bool
@export var cooldownTime: float
@export var makeBarVisible: bool = true
var ongoing: bool = false
var cooldownTimeInternal: float

func _ready() -> void:
	$ProgressBar.max_value = cooldownTime
	$ProgressBar.value = cooldownTime
	cooldownTimeInternal = cooldownTime

func _process(delta: float) -> void:
	if ongoing:
		if cooldownTimeInternal <= 0.0:
			endTimer()
			return
		cooldownTimeInternal -= delta * (1.0 + (float(GameManager.getNumPeopleWatching()) * 2 / 3))
		$ProgressBar.value = cooldownTimeInternal

func beginTimer():
	if cooldown:
		ongoing = true
		if makeBarVisible:
			$ProgressBar.visible = true
		$ProgressBar.value = cooldownTime
		cooldownTimeInternal = cooldownTime

func endTimer():
	if cooldown:
		ongoing = false
		if makeBarVisible:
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
