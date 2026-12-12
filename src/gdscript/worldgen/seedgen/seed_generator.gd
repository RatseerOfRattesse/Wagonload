class_name SeedGenerator
extends Node
## An engine that creates a world-size heightmap, temperature map, humidity map, and biome map.
##
## These map images are then stored into the save folder and preloaded on loading a save. From there, the [WorldGenerator] upscales noisemaps deterministically to high-res active regions and decides which blocks go where.

@onready var l0_uplift_shader:Shader = load("res://src/gdscript/worldgen/seedgen/l0_uplift.gdshader")
@onready var l0_land_sea_shader:Shader = load("res://src/gdscript/worldgen/seedgen/l0_land_sea.gdshader")
var shader_material:ShaderMaterial = ShaderMaterial.new()

var noise = FastNoiseLite.new()
var rng = RandomNumberGenerator.new()

var heightmap:Image
var temp_map:Image
var humidity_map:Image
var biome_map:Image

var l0_uplift:Image
var l0_land_sea:Image
## Range 0.0-1.0, computed as random x+0.125 to x+0.125. The 0.125 boost is to always give it some continents at lower percentages.
var continent_density:float = 0.3
## Range 0.0-1.0, percentage of continents to skip. Skipped continent zones become ocean zones.
var continent_skip:float = 0.7

var input_seed:int

## Core generator function.
func generate(newSeed:int):
	input_seed = newSeed
	rng.seed = input_seed
	
	l0_land_sea = await shader_noise("l0_land_sea")
	l0_uplift = await shader_noise("l0_uplift")
	save_png(l0_uplift, "user://saves/l0_uplift.png")
	save_png(l0_land_sea, "user://saves/l0_land_sea.png")

func get_maps() -> Array[Image]:
	return [l0_uplift, l0_land_sea]

func save_png(image:Image, path:String):
	var error : Error = image.save_png(path)
	if error == OK:
		print("OK")
	else:
		print("ERROR: ", error)

func shader_noise(layer_id:String) -> Image:
	match layer_id:
		"l0_uplift":
			init_uplift()
		"l0_land_sea":
			init_land_sea()
	await RenderingServer.frame_post_draw
	var texture = $Noise.get_texture()
	var image = texture.get_image()
	return image
	
func init_uplift():
	shader_material.set_shader(l0_uplift_shader)
	
	seed_quad()
	
	$Noise/ColorRect.material = shader_material

func init_land_sea():
	shader_material.set_shader(l0_land_sea_shader)
	
	seed_quad()
	
	shader_material.set_shader_parameter("continentSkip", continent_skip)
	
	var offsets:Array
	for i in 3:
		@warning_ignore("integer_division")
		rng.seed = input_seed + i
		offsets.append(rng.randf()*100+400)
	rng.seed = input_seed
	shader_material.set_shader_parameter("noiseOffset", Vector3(offsets[0], offsets[1], offsets[2]))
	
	var densities:Array
	for i in 3:
		@warning_ignore("integer_division")
		rng.seed = input_seed + i
		var value:float = rng.randf()*0.1+continent_density
		densities.append(value)
	rng.seed = input_seed
	shader_material.set_shader_parameter("continentDensity", Vector3(densities[0], densities[1], densities[2]))
	#print(densities)
	
	$Noise/ColorRect.material = shader_material
	
func seed_quad():
	for i in 4:
		@warning_ignore("integer_division")
		rng.seed = input_seed + i
		shader_material.set_shader_parameter("seed" + str(i), rng.randf()*1000)
		#print(rng.randf()*1000)
	rng.seed = input_seed
