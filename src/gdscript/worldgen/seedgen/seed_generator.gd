class_name SeedGenerator
extends Node
## An engine that creates a world-size heightmap, temperature map, humidity map, and biome map.
##
## These map images are then stored into the save folder and preloaded on loading a save. From there, the [WorldGenerator] upscales noisemaps deterministically to high-res active regions and decides which blocks go where.

@onready var main = get_node("/root/Main")

## A blank [ShaderMaterial] whose [Shader] gets swapped out for every layer of generation.
var shader_material:ShaderMaterial = ShaderMaterial.new()
## The [RandomNumberGenerator] used by this class.
var rng:RandomNumberGenerator = RandomNumberGenerator.new()

## The rendered Continents layer, available for all worlds created. Stored here and requested elsewhere through [Main]. Contains the data for the zones containing continents.
var l0_continents:Image
## The rendered Uplift-1 layer, available for all worlds created. Stored here and requested elsewhere through [Main]. First rough pass of topography.
var l0_uplift_1:Image
## The rendered Uplift-2 layer, available for all worlds created. Stored here and requested elsewhere through [Main]. Blends out edges for smoother terrain.
var l0_uplift_2:Image
## The rendered Fractal Brownian Motion Layer, available for all worlds created. Stored here and requested elsewhere through [Main]. Used to apply noise to the [member l0_uplift_3] layer.
var l0_fbm:Image
## The rendered Uplift-3 layer, available for all worlds created. Stored here and requested elsewhere through [Main]. Applies Fractal Brownian Motion noise to [member l0_uplift_2], creating interesting coastlines and final rough heightmap.
var l0_uplift_3:Image
## The rendered Landmass layer, available for all worlds created. Stored here and requested elsewhere through [Main]. Displays landmasses, AKA what rises above sea level.
var l0_landmass:Image

var options:Dictionary[String, Variant] = {
	"world_height": 1000,
	"l0_continent_skip": 70,
	"l0_continent_size": 90,
	"l0_sea_level": 350,
}

var world_height:float = 1000

## Range 0-100%, percentage of continents to skip. Skipped continent zones become ocean zones.
var l0_continent_skip:float = 70
## Range 0-100%, size of continents.
var l0_continent_size:float = 90

## Range 0-<[member world_height]>, sea level.
var l0_sea_level:float = 350;

## The seed for which all generation is determined, fed to [member rng].
var input_seed:int

## Core generator function, called exclusively from [Main] on world creation.
func generate(newSeed:int):
	
	input_seed = newSeed
	rng.seed = input_seed
	
	options = main.get_seed_options()
	updateOptions()
	
	l0_continents = await shader_noise("l0_continents")
	l0_uplift_1 = await shader_noise("l0_uplift_1")
	l0_uplift_2 = await shader_noise("l0_uplift_2")
	l0_fbm = await shader_noise("l0_fbm")
	l0_uplift_3 = await shader_noise("l0_uplift_3")
	l0_landmass = await shader_noise("l0_landmass")
	save_png(l0_continents, "user://saves/l0_continents.png")
	save_png(l0_uplift_3, "user://saves/l0_uplift_3.png")
	save_png(l0_landmass, "user://saves/l0_landmass.png")

func updateOptions():
	print(options)
	world_height = options["world_height"]
	l0_continent_skip = options["l0_continent_skip"]
	l0_continent_size = options["l0_continent_size"]
	l0_sea_level = options["l0_sea_level"]

## Returns the maps in a [Dictionary]. Called exclusively from [Main] to access seed data.
func get_maps() -> Dictionary[String, Image]:
	return {
		"l0_continents": l0_continents,
		"l0_uplift_1": l0_uplift_1,
		"l0_uplift_2": l0_uplift_2,
		"l0_fbm": l0_fbm,
		"l0_uplift_3": l0_uplift_3,
		"l0_landmass": l0_landmass
	}

## General purpose function to turn an [Image] into a PNG and save it into the world folder.
func save_png(image:Image, path:String):
	var error : Error = image.save_png(path)
	if error == OK:
		print("OK")
	else:
		print("ERROR: ", error)

## Run a shader on the SubViewport and export it as an [Image].
func shader_noise(layer_id:String) -> Image:
	match layer_id:
		"l0_continents":
			init_continents()
		"l0_uplift_1":
			init_uplift_1()
		"l0_uplift_2":
			init_uplift_2()
		"l0_fbm":
			init_fbm()
		"l0_uplift_3":
			init_uplift_3()
		"l0_landmass":
			init_landmass()
	await RenderingServer.frame_post_draw
	var texture = $Noise.get_texture()
	var image = texture.get_image()
	return image
	
## Run the continents shader. Contains the data for the zones containing continents.
func init_continents():
	shader_material.set_shader(load("res://src/gdscript/worldgen/seedgen/l0_continents.gdshader"))
	
	seeds(4)
	
	shader_material.set_shader_parameter("continent_size", 100-l0_continent_size)
	shader_material.set_shader_parameter("continent_skip", l0_continent_skip/100)
	
	var offsets:Array
	for i in 3:
		@warning_ignore("integer_division")
		rng.seed = input_seed + i
		offsets.append(rng.randf()*100+400)
	rng.seed = input_seed
	shader_material.set_shader_parameter("noise_offset", Vector3(offsets[0], offsets[1], offsets[2]))
	
	var densities:Array
	for i in 3:
		@warning_ignore("integer_division")
		rng.seed = input_seed + i
		var value:float = rng.randf()*0.1+(rng.randf()*0.1+0.25)
		densities.append(value)
	rng.seed = input_seed
	shader_material.set_shader_parameter("continent_density", Vector3(densities[0], densities[1], densities[2]))
	#print(densities)
	
	$Noise/ColorRect.material = shader_material

## Run the uplift-1 shader. First rough pass of topography.
func init_uplift_1():
	shader_material.set_shader(load("res://src/gdscript/worldgen/seedgen/l0_uplift_1.gdshader"))
	
	seeds(4)
	
	shader_material.set_shader_parameter("cell_density", 100-l0_continent_size)
	shader_material.set_shader_parameter("continents", ImageTexture.create_from_image(l0_continents))
	
	$Noise/ColorRect.material = shader_material

## Run the uplift-2 shader. Blends out edges for smoother terrain.
func init_uplift_2():
	shader_material.set_shader(load("res://src/gdscript/worldgen/seedgen/l0_uplift_2.gdshader"))
	
	shader_material.set_shader_parameter("uplift_1", ImageTexture.create_from_image(l0_uplift_1))
	
	$Noise/ColorRect.material = shader_material

## Run the Fractial Brownian Motion shader. Used to apply noise to the [member l0_uplift_3] layer.
func init_fbm():
	shader_material.set_shader(load("res://src/gdscript/worldgen/seedgen/l0_fbm.gdshader"))
	
	seeds(3)
	
	shader_material.set_shader_parameter("size", (100-l0_continent_size)*2)
	
	$Noise/ColorRect.material = shader_material

## Run the uplift-3 shader. Applies Fractal Brownian Motion noise to [member l0_uplift_2], creating interesting coastlines and final rough heightmap.
func init_uplift_3():
	shader_material.set_shader(load("res://src/gdscript/worldgen/seedgen/l0_uplift_3.gdshader"))
	
	shader_material.set_shader_parameter("continents", ImageTexture.create_from_image(l0_continents))
	shader_material.set_shader_parameter("uplift_2", ImageTexture.create_from_image(l0_uplift_2))
	shader_material.set_shader_parameter("fbm", ImageTexture.create_from_image(l0_fbm))
	
	$Noise/ColorRect.material = shader_material

## Run the uplift-3 shader. Displays landmasses, AKA what rises above sea level.
func init_landmass():
	shader_material.set_shader(load("res://src/gdscript/worldgen/seedgen/l0_landmass.gdshader"))
	
	shader_material.set_shader_parameter("uplift", ImageTexture.create_from_image(l0_uplift_3))
	shader_material.set_shader_parameter("sea_level", l0_sea_level/world_height)
	
	$Noise/ColorRect.material = shader_material
	
## Makes seeds for shaders.
func seeds(count:int):
	for i in count:
		@warning_ignore("integer_division")
		rng.seed = input_seed + i
		shader_material.set_shader_parameter("seed" + str(i), rng.randf()*1000)
		#print(rng.randf()*1000)
	rng.seed = input_seed
