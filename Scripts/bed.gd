extends Node3D
var writtenToLabel: int = -1

func _on_static_body_3d_body_entered(body: Node3D) -> void:
	if body is Player:
		writtenToLabel = TextManager.addText("SLEEP")
		GameManager.setGameCanEnd(true)

func _on_static_body_3d_body_exited(body: Node3D) -> void:
	if body is Player:
		TextManager.removeText(writtenToLabel)
		GameManager.setGameCanEnd(false)
