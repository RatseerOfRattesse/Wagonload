class_name WGProgressBar
extends TextureProgressBar

@export var icon:Texture2D
@export var label:String

func _ready() -> void:
	$Sprite2D.texture = icon
	$Label.text = label
