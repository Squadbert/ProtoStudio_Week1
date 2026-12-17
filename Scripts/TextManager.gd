extends Node

@onready var label0 = $UI/Label0
@onready var label1 = $UI/Label1
@onready var label2 = $UI/Label2
var labels:Array[Label] = []
var labelOwners:Array[int] = [-1,-1,-1]
var writingCount:int = 0

func _ready() -> void:
	label0.visible = false
	label1.visible = false
	label2.visible = false
	labels.append(label0)
	labels.append(label1)
	labels.append(label2)

func addText(text:String, specificWriting = -1) -> int:
	if specificWriting > -1:
		for i in range(labels.size()):
			if labelOwners[i] == specificWriting:
				labels[i].text = text
				labels[i].visible = true
				return specificWriting
		print("Writing ID no longer valid: ", specificWriting)
		return -1
	else:
		var writingLabel:int = 0
		for label in labels:
			if !label.visible:
				break
			writingLabel += 1
		
		if writingLabel >= labels.size():
			writingLabel = 0
			for i in range(1, labels.size()):
				if labelOwners[i] < labelOwners[writingLabel]:
					writingLabel = i
		
		var newWriting: int = writingCount
		writingCount += 1
		labels[writingLabel].text = text
		labels[writingLabel].visible = true
		labelOwners[writingLabel] = newWriting
		return newWriting

func removeText(specificWriting = -1) -> int:
	for i in range(labels.size()):
		if labelOwners[i] == specificWriting:
			labels[i].text = ""
			labels[i].visible = false
			labelOwners[i] = -1
			print("Successful delete")
			break
	return -1
