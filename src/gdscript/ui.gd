extends Control

var currentScreen:Node

func instantiate(scene:PackedScene):
	for child in get_children():
		child.queue_free()
	add_child(scene.instantiate())
	currentScreen = get_child(0)

func parse_ui_context(context:String):
	match context:
		"world_creation":
			instantiate(load("res://src/gdscript/ui/world_creation_screen/world_creation_screen.tscn"))
		"title_screen":
			instantiate(load("res://src/gdscript/ui/title_screen/title.tscn"))
