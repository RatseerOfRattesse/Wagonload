extends Screen

var acting_seed:int
var last_seed:int
var maps:Dictionary[String, Image]
var lastPressed:int

func _init() -> void:
	super("title_screen")

func _ready() -> void:
	super()
	$SeedInput.connect("text_changed", updateSeed)
	$Preview.connect("pressed", preview_pressed)
	$LayersContainer/LayerButtons/L0LandSea.connect("visibility", toggle_map.bind(0))
	$LayersContainer/LayerButtons/L0LandSea.connect("selected", select_layer.bind(0))
	$LayersContainer/LayerButtons/L0Uplift.connect("visibility", toggle_map.bind(1))
	$LayersContainer/LayerButtons/L0Uplift.connect("selected", select_layer.bind(1))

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
		$Layers/L0Uplift.texture = ImageTexture.create_from_image(maps["l0_uplift_1"])
		$Layers/L0LandSea.texture = ImageTexture.create_from_image(maps["l0_land_sea"])

func select_layer(index:int):
	lastPressed = index

func toggle_map(index:int):
	var button = $LayersContainer/LayerButtons.get_child(index)
	var layer = $Layers.get_child(index)
	lastPressed = index
	layer.visible = !layer.visible
	button.updateIcon(layer.visible)

func _on_opacity_value_changed(value: float) -> void:
	var button = $LayersContainer/LayerButtons.get_child(lastPressed)
	var layer = $Layers.get_child(lastPressed)
	layer.update_opacity(value)
	layer.show()
	button.update(layer.opacity)
