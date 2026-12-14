extends CharacterBody3D
class_name Player
@onready var camera = get_node("PlayerCamera")
const SPEED = 5.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

func _on_look_left_pressed() -> void:
	rotation.y += deg_to_rad(30)


func _on_look_right_pressed() -> void:
	rotation.y -= deg_to_rad(30)
