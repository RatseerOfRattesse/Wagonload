extends Screen

var acting_seed:int
var last_seed:int
var maps:Dictionary[String, Image]
var lastPressed:int

var world_height:float = 1000

var options:Dictionary[String, Variant] = {
	"world_height": 1000,
	"l0_continent_skip": 70,
	"l0_continent_size": 90,
	"l0_sea_level": 350,
}

var last_options:Dictionary[String, Variant] = {
	"world_height": 1000,
	"l0_continent_skip": 70,
	"l0_continent_size": 90,
	"l0_sea_level": 350,
}

## Range 0-100%, percentage of continents to skip. Skipped continent zones become ocean zones.
var l0_continent_skip:float = 70
## Range 0-100%, size of continents.
var l0_continent_size:float = 90

## Range 0-<[member world_height]>, sea level.
var l0_sea_level:float = 350;

func _init() -> void:
	super("title_screen")

func _ready() -> void:
	super()
	$SeedInput.connect("text_changed", updateSeed)
	$Preview.connect("pressed", preview_pressed)
	$LayersContainer/LayerButtons/L0Continents.connect("visibility", toggle_map.bind(0))
	$LayersContainer/LayerButtons/L0Continents.connect("selected", select_layer.bind(0))
	$LayersContainer/LayerButtons/L0Uplift.connect("visibility", toggle_map.bind(1))
	$LayersContainer/LayerButtons/L0Uplift.connect("selected", select_layer.bind(1))
	$LayersContainer/LayerButtons/L0Landmass.connect("visibility", toggle_map.bind(2))
	$LayersContainer/LayerButtons/L0Landmass.connect("selected", select_layer.bind(2))
	hide_options()

func getOptions() -> Dictionary[String, Variant]:
	options = {
		"world_height": world_height,
		"l0_continent_skip": l0_continent_skip,
		"l0_continent_size": l0_continent_size,
		"l0_sea_level": l0_sea_level,
	}
	return options

func updateSeed(input:String):
	if input != null:
		if !input.is_valid_int():
			acting_seed = input.hash()
		else:
			acting_seed = input.to_int()
		$Warning.text = "Seed is valid."
	else:
		$Warning.text = "Seed is empty!"

var i = 0
func preview_pressed():
	getOptions()
	if (acting_seed != null && acting_seed != last_seed) || (options != last_options):
		last_seed = acting_seed
		last_options = options
		main.acting_seed = acting_seed
		maps = await main.get_seed_maps()
		$Layers/L0Uplift.texture = ImageTexture.create_from_image(maps["l0_uplift_3"])
		$Layers/L0Continents.texture = ImageTexture.create_from_image(maps["l0_continents"])
		$Layers/L0Landmass.texture = ImageTexture.create_from_image(maps["l0_landmass"])

func select_layer(index:int):
	lastPressed = index
	match index:
		0:
			hide_options()
			$OptionsContainer/Continents.show()
		2:
			hide_options()
			$OptionsContainer/Landmass.show()
		_:
			hide_options()

func hide_options():
	for child in $OptionsContainer.get_children():
				child.hide()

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
	button.update(layer.opacity)


func _on_sea_level_changed(value: float) -> void:
	l0_sea_level = value as int
	
func _on_continent_skip_changed(value: float) -> void:
	l0_continent_skip = value as int

func _on_continent_size_changed(value: float) -> void:
	l0_continent_size = value as int
