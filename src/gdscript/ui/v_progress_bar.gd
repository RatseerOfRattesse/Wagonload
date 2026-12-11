class_name WGVProgressBar
extends WGProgressBar

func _ready() -> void:
	super()
	var words = label.split("")
	var finalText = ""
	for word in words:
		finalText += word + "\n"
	$Label.text = finalText
