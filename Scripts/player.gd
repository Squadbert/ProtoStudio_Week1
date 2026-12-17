extends CharacterBody3D
class_name Player
const SPEED = 2.0
var ongoingActions: Array[Node] = []
var hasWokenUpOnce: bool = false
var ready_to_fade_out: bool = false
var fade_duration: float = 1.0

func _ready() -> void:
	for node in $UI/Background.get_children():
		node.visible = false
	for node in $UI/Head.get_children():
		node.visible = false
	for node in $UI/Arms.get_children():
		node.visible = false
	$UI/Body/LookLeft.visible = false
	$UI/Body/LookRight.visible = false
	$UI/Body/Sleep.visible = false
	for node in $UI/Legs.get_children():
		node.visible = false

func _process(_delta: float) -> void:
	for action in ongoingActions:
		if action.ongoing == false:
			cancelAction(action)
			ongoingActions.erase(action)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
#--------------------------------------------------
#--------------------------------------------------
#--------------------------------------------------
func cancelAction(action):
	var nodeName = action.name
	match nodeName:
		"StepAhead":
			velocity = Vector3.ZERO
		"StepBack":
			velocity = Vector3.ZERO
		"WalkAhead":
			velocity = Vector3.ZERO
		"WalkBack":
			velocity = Vector3.ZERO

func isLeftClick(event: InputEvent) -> bool:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			return true
	return false

func convertActionsToString():
	var actionsString:Array[String] = []
	for action in ongoingActions:
		actionsString.append(action.name)
	return actionsString
	
func wakeUpSequence():
	await get_tree().create_timer(1.0).timeout
	for node in $UI/Background.get_children():
		nodeFadeIn(node)
	for node in $UI/Head.get_children():
		nodeFadeIn(node)
	for node in $UI/Arms.get_children():
		nodeFadeIn(node)
	nodeFadeIn($UI/Body/LookLeft)
	nodeFadeIn($UI/Body/LookRight)
	nodeFadeIn($UI/Body/Sleep)
	for node in $UI/Legs.get_children():
		nodeFadeIn(node)

func nodeFadeIn(node:Node):
	node.visible = true
	node.modulate = Color.TRANSPARENT
	var tween: Tween
	tween = get_tree().create_tween()
	tween.tween_property(node, "modulate", Color.WHITE, fade_duration)
	tween.finished.connect(func(): ready_to_fade_out = true)
#--------------------------------------------------
#--------------------------------------------------
#--------------------------------------------------
func _on_smile_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Head/Smile)

func _on_frown_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Head/Frown)

func _on_scowl_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Head/Scowl)

func _on_cry_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Head/Cry)
#--------------------------------------------------
func _on_wave_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Arms/Wave)

func _on_raise_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Arms/Raise)

func _on_extend_out_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Arms/ExtendOut)

func _on_shrug_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Arms/Shrug)
#--------------------------------------------------
func _on_look_left_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		rotation.y += deg_to_rad(30)

func _on_look_right_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		rotation.y -= deg_to_rad(30)

func _on_wake_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		$CameraBlocker.visible = false
		if !hasWokenUpOnce:
			wakeUpSequence()
			hasWokenUpOnce = true

func _on_sleep_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		$CameraBlocker.visible = true
#--------------------------------------------------
func _on_step_ahead_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		velocity = -global_transform.basis.z * SPEED
		ongoingActions.append($UI/Legs/StepAhead)

func _on_step_back_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		velocity = -global_transform.basis.z * -SPEED
		ongoingActions.append($UI/Legs/StepBack)

func _on_walk_ahead_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		velocity = -global_transform.basis.z * SPEED
		ongoingActions.append($UI/Legs/WalkAhead)

func _on_walk_back_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		velocity = -global_transform.basis.z * -SPEED
		ongoingActions.append($UI/Legs/WalkBack)
