class_name WGVProgressBar
extends WGProgressBar

func _ready() -> void:
	super()
	var chars = label.split("")
	var finalText = ""
	for character in chars:
		finalText += character + "\n"
	$Label.text = finalText
