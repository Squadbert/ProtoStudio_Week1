extends CharacterBody3D
class_name Player
@onready var camera = get_node("PlayerCamera")
const SPEED = 2.0
var ongoingActions: Array[Node] = []

func _physics_process(delta: float) -> void:
	for action in ongoingActions:
		if action.ongoing == false:
			cancelAction(action)
			ongoingActions.erase(action)
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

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
func _on_look_left_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		rotation.y += deg_to_rad(30)

func _on_look_right_gui_input(event: InputEvent) -> void:
	if isLeftClick(event):
		rotation.y -= deg_to_rad(30)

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
