extends Node

func _on_quit_pressed() -> void:
	get_tree().quit()

func _ready() -> void:
	$Text2.text = "You made " + str(GameManager.numUpsetPeople) + " people mad by\nexisting \"incorrectly\"."
	if GameManager.numUpsetPeople > 0:
		$Text3.text = "I wish you live a happy, free life."
	else:
		$Text3.text = "I wish you live a happy, free life."
