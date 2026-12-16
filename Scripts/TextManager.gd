extends Node

@onready var label0 = $UI/Label0
@onready var label1 = $UI/Label1
@onready var label2 = $UI/Label2
var labels:Array[Label] = []

func _ready() -> void:
	label0.visible = false
	label1.visible = false
	label2.visible = false
	labels.append(label0)
	labels.append(label1)
	labels.append(label2)

func addText(text:String, specificWriting = -1) -> int:
	if specificWriting > -1 && specificWriting < labels.size():
		labels[specificWriting].text = text
		labels[specificWriting].visible = true
		return specificWriting
	else:
		var writingLabel = 0
		for label in labels:
			if !label.visible:
				label.text = text
				label.visible = true
				break
			writingLabel += 1
		if writingLabel >= labels.size():
			print("Nothing Written! Max dialogue")
			return -1
		else:
			print("Writing to " + str(writingLabel))
			return writingLabel

func removeText(specificWriting = -1) -> int:
	if specificWriting > -1 && specificWriting < labels.size():
		labels[specificWriting].text = ""
		labels[specificWriting].visible = false
	else:
		print("Nonvalid writing number: " + str(specificWriting))
	return -1
