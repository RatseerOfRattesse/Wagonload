extends Screen

var acting_seed:int
var last_seed:int
var maps:Array[Image]

func _ready():
	super()
	prevScreen = "title_screen"
	$SeedInput.connect("text_changed", updateSeed)
	$Preview.connect("pressed", preview_pressed)
	$LayersContainer/LayerButtons/Worley.connect("pressed", toggle_map.bind(1))
	$LayersContainer/LayerButtons/Voronoi.connect("pressed", toggle_map.bind(2))
	$Layers/VoronoiLayer.hide()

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
	$Layers.get_child(index).visible = !$Layers.get_child(index).visible
	var state:String
	if $Layers.get_child(index).visible == true:
		state = "ON"
	else:
		state = "OFF"
	$LayerButtons.get_child(index-1).text = $LayerButtons.get_child(index-1).name + ": " + state
