class_name WGProgressBar
extends TextureProgressBar

@export var icon:Texture2D
@export var label:String
@export var unit:String

func _ready() -> void:
	$Sprite2D.texture = icon
	$Label.text = label + ": " + str(value) + unit
