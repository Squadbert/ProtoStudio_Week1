extends CharacterBody3D
class_name Player
const SPEED = 2.0
var ongoingActions: Array[Node] = []
var hasWokenUpOnce: bool = false
var ready_to_fade_out: bool = false
var fade_duration: float = 0.5
const HEAD = {
	"NEUTRAL": preload("res://Assets/Player/mc_face_neutral.png"),
	"SMILE": preload("res://Assets/Player/mc_face_smile.png"),
	"FROWN": preload("res://Assets/Player/mc_face_frown.png"),
	"SCOWL": preload("res://Assets/Player/mc_face_scowl.png"),
	"CRY": preload("res://Assets/Player/mc_face_cry.png")
}
const ARMS = {
	"NEUTRAL": preload("res://Assets/Player/mc_arms_neutral.png"),
	"WAVE": preload("res://Assets/Player/mc_arms_wave.png"),
	"RAISE": preload("res://Assets/Player/mc_arms_raise.png"),
	"EXTEND": preload("res://Assets/Player/mc_arms_extend.png"),
	"SHRUG": preload("res://Assets/Player/mc_arms_shrug.png")
}
var walkPauseTimer: float = 0.0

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

func _process(delta: float) -> void:
	for i in range(ongoingActions.size()-1, -1, -1):
		if ongoingActions[i].ongoing == false:
			var finishedAction = ongoingActions[i]
			ongoingActions.remove_at(i)
			cancelAction(finishedAction)
	if walking():
		if !$AudioStreamPlayer.playing:
			walkPauseTimer -= delta
			if walkPauseTimer <= 0.0:
				walkPauseTimer = 0.5
				$AudioStreamPlayer.play()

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
			if velocity.normalized().dot(-global_transform.basis.z.normalized()) > 0.0 || velocity.normalized().dot(-global_transform.basis.x.normalized()) > 0.0:
				velocity = Vector3.ZERO
		"StepBack":
			if velocity.normalized().dot(-global_transform.basis.z.normalized()) < 0.0 || velocity.normalized().dot(-global_transform.basis.x.normalized()) < 0.0:
				velocity = Vector3.ZERO
		"WalkAhead":
			if velocity.normalized().dot(-global_transform.basis.z.normalized()) > 0.0 || velocity.normalized().dot(-global_transform.basis.x.normalized()) > 0.0:
				velocity = Vector3.ZERO
		"WalkBack":
			if velocity.normalized().dot(-global_transform.basis.z.normalized()) < 0.0 || velocity.normalized().dot(-global_transform.basis.x.normalized()) < 0.0:
				velocity = Vector3.ZERO
		"Smile", "Frown", "Scowl", "Cry":
			if !hasOngoingHeadAction():
				setHead(HEAD.NEUTRAL)
		"Wave", "Raise", "Extend", "Shrug":
			if !hasOngoingArmAction():
				setArms(ARMS.NEUTRAL)

func hasOngoingHeadAction() -> bool:
	for action in ongoingActions:
		if action.get_parent() == $UI/Head:
			return true
	return false

func hasOngoingArmAction() -> bool:
	for action in ongoingActions:
		if action.get_parent() == $UI/Arms:
			return true
	return false

func walking() -> bool:
	for action in ongoingActions:
		if action == $UI/Legs/WalkAhead || action == $UI/Legs/WalkBack:
			return true
	return false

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
	var tween: Tween
	if node is MeshInstance3D:
		node.get_active_material(0).albedo_color = Color(0,0,0,0)
		tween = get_tree().create_tween()
		tween.tween_property(node.get_active_material(0), "albedo_color", Color.BLACK, fade_duration)
		tween.finished.connect(func(): ready_to_fade_out = true)
	else:
		node.modulate = Color.TRANSPARENT
		tween = get_tree().create_tween()
		tween.tween_property(node, "modulate", Color.WHITE, fade_duration)
		tween.finished.connect(func(): ready_to_fade_out = true)
	return tween

func nodeFadeOut(node:Node):
	node.visible = true
	var tween: Tween
	if node is MeshInstance3D:
		node.get_active_material(0).albedo_color = Color.BLACK
		tween = get_tree().create_tween()
		tween.tween_property(node.get_active_material(0), "albedo_color", Color(0,0,0,0), fade_duration)
		tween.finished.connect(func(): ready_to_fade_out = false)
	else:
		node.modulate = Color.WHITE
		tween = get_tree().create_tween()
		tween.tween_property(node, "modulate", Color.TRANSPARENT, fade_duration)
		tween.finished.connect(func(): ready_to_fade_out = false)
	return tween

func setHead(texture:Texture2D):
	$PlayerVisual/Head.texture = texture

func setArms(texture:Texture2D):
	$PlayerVisual/Arms.texture = texture
#--------------------------------------------------
#--------------------------------------------------
#--------------------------------------------------
func _on_smile_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Head/Smile)
		setHead(HEAD.SMILE)

func _on_frown_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Head/Frown)
		setHead(HEAD.FROWN)

func _on_scowl_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Head/Scowl)
		setHead(HEAD.SCOWL)

func _on_cry_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Head/Cry)
		setHead(HEAD.CRY)
#--------------------------------------------------
func _on_wave_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Arms/Wave)
		setArms(ARMS.WAVE)

func _on_raise_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Arms/Raise)
		setArms(ARMS.RAISE)

func _on_extend_out_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Arms/Extend)
		setArms(ARMS.EXTEND)

func _on_shrug_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		ongoingActions.append($UI/Arms/Shrug)
		setArms(ARMS.SHRUG)
#--------------------------------------------------
func _on_look_left_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		rotation.y += deg_to_rad(30)

func _on_look_right_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		rotation.y -= deg_to_rad(30)

func _on_wake_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		nodeFadeOut($CameraBlocker)
		$PlayerVisual/Body.visible = false
		if !hasWokenUpOnce:
			wakeUpSequence()
			hasWokenUpOnce = true

func _on_sleep_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		var tween = nodeFadeIn($CameraBlocker)
		$PlayerVisual/Body.visible = true
		if GameManager.getGameCanEnd():
			await tween.finished
			await get_tree().create_timer(0.5).timeout
			get_tree().change_scene_to_file("res://Scenes/End.tscn")
#--------------------------------------------------
func _on_step_ahead_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		velocity = -global_transform.basis.z * SPEED
		ongoingActions.append($UI/Legs/StepAhead)
		$AudioStreamPlayer.play()

func _on_step_back_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		velocity = -global_transform.basis.z * -SPEED
		ongoingActions.append($UI/Legs/StepBack)
		$AudioStreamPlayer.play()

func _on_walk_ahead_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		velocity = -global_transform.basis.z * SPEED
		ongoingActions.append($UI/Legs/WalkAhead)

func _on_walk_back_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		velocity = -global_transform.basis.z * -SPEED
		ongoingActions.append($UI/Legs/WalkBack)
