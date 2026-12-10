extends TextureProgressBar

@export var icon:Texture2D
@export var label:String

func _ready() -> void:
	$Sprite2D.texture = icon
	var words = label.split("")
	var finalText = ""
	for word in words:
		finalText += word + "\n"
	$Label.text = finalText
