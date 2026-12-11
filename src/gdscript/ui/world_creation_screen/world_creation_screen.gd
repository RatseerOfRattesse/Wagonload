extends Screen

var acting_seed:int
var last_seed:int
var maps:Array[Image]
var lastPressed:int

func _init() -> void:
	super("title_screen")

func _ready() -> void:
	super()
	$SeedInput.connect("text_changed", updateSeed)
	$Preview.connect("pressed", preview_pressed)
	$LayersContainer/LayerButtons/Worley.connect("pressed", toggle_map.bind(0))
	$LayersContainer/LayerButtons/Voronoi.connect("pressed", toggle_map.bind(1))

func updateSeed(input:String):
	if input != null:
		if !input.is_valid_int():
			acting_seed = input.hash()
		else:
			acting_seed = input.to_int()
		$Warning.text = "Seed is valid."
	else:
		$Warning.text = "Seed is empty!"

func preview_pressed():
	if acting_seed != null && acting_seed != last_seed:
		last_seed = acting_seed
		main.acting_seed = acting_seed
		maps = await main.getSeedMaps()
		$Layers/WorleyLayer.texture = ImageTexture.create_from_image(maps[0])
		$Layers/VoronoiLayer.texture = ImageTexture.create_from_image(maps[1])
		
func toggle_map(index:int):
	var button = $LayersContainer/LayerButtons.get_child(index)
	var layer = $Layers.get_child(index)
	lastPressed = index
	if layer.opacity > 50:
		layer.update_opacity(0)
	else:
		layer.update_opacity(100)
	button.text = button.name + ": " + str(layer.opacity as int) + "%"
	$Opacity.changeVal(layer.opacity)


func _on_opacity_value_changed(value: float) -> void:
	var button = $LayersContainer/LayerButtons.get_child(lastPressed)
	var layer = $Layers.get_child(lastPressed)
	layer.update_opacity(value)
	button.text = button.name + ": " + str(layer.opacity as int) + "%"
