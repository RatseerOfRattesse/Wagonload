class_name WGSlider
extends TextureProgressBar

@export var icon:Texture2D
@export var label:String
@export var unit:String

func _ready() -> void:
	$HBoxContainer/Sprite2D.texture = icon
	$HBoxContainer/Label.text = label + ": " + str(value) + unit
	$HSlider.size.x = size.x
	$HSlider.max_value = max_value
	$HSlider.value = value

func _on_value_changed(val: float) -> void:
	value = val
	$HSlider.value = value
	$HBoxContainer/Label.text = label + ": " + str(value as int) + unit

func changeVal(val: float):
	value = val
	$HSlider.value = value
	$HBoxContainer/Label.text = label + ": " + str(value as int) + unit
