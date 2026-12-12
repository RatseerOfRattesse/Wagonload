extends Control

signal selected
signal visibility

@export var layer_name:String

func _ready() -> void:
	$Button.text = layer_name + ": 100%"

func _on_selected() -> void:
	selected.emit()

func _on_toggled() -> void:
	visibility.emit()
	
func update(opacity:float):
	$Button.text = layer_name + ": " + str(opacity as int) + "%"
	
func updateIcon(isVisible:bool):
	if isVisible:
		$IconButton.remove_theme_color_override("icon_normal_color")
	else:
		$IconButton.add_theme_color_override("icon_normal_color", Color("#0000005a"))
