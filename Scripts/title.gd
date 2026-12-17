extends Node

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_scene.tscn")

func _on_credits_pressed() -> void:
	$CreditsText.visible = true

func _on_quit_pressed() -> void:
	get_tree().quit()
