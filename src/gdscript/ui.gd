extends Control

@onready var world_creation_screen = preload("res://src/gdscript/ui/world_creation_screen/world_creation_screen.tscn")

var currentScreen:Node

func instantiate(scene:PackedScene):
	for child in get_children():
		child.queue_free()
	add_child(scene.instantiate())
	currentScreen = get_child(0)

func parse_ui_context(context:String):
	match context:
		"world_creation":
			init_world_creation()

func init_world_creation():
	instantiate(world_creation_screen)
