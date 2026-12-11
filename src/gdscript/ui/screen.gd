class_name Screen
extends Control

@onready var main = get_node("/root/Main")

var prevScreen:String

func _init(screen: String) -> void:
	prevScreen = screen

func _ready() -> void:
	if get_node_or_null("Back"):
		$Back.connect("pressed", returnScreen)
	
func returnScreen():
	main.ui_context = prevScreen
