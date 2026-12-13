class_name Main
extends Node
## The main entrypoint of the game.
##
## Will use a GameContext to derive what children to run.
## Active children: UI, World. Entrypoints; swap their children from UIContext.
## Ethereal children: SeedGenerator

@onready var seed_generator = $SeedGenerator
@onready var ui = $UI
@onready var title_screen = preload("res://src/gdscript/ui/title_screen/title.tscn")

var acting_seed:int
var ui_context:String = "title_screen"
var last_ui_context:String = "title_screen"

func _ready() -> void:
	var error:Error = DirAccess.make_dir_recursive_absolute("user://saves/")
	if error == OK:
		print("OK")
	else:
		print("ERROR: ", error)
	$UI.instantiate(title_screen)

func _process(_delta: float) -> void:
	if ui_context != last_ui_context:
		updateUI()

func updateUI():
	ui.parse_ui_context(ui_context)
	last_ui_context = ui_context

func get_seed_options() -> Dictionary[String, Variant]:
	return $UI/WorldCreationScreen.getOptions()

func get_seed_maps() -> Dictionary[String, Image]:
	await seed_generator.generate(acting_seed)
	return seed_generator.get_maps()
