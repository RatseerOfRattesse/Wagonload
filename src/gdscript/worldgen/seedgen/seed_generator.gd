class_name SeedGenerator
extends Node
## An engine that creates a world-size heightmap, temperature map, humidity map, and biome map.
##
## These map images are then stored into the save folder and preloaded on loading a save. From there, the [WorldGenerator] upscales noisemaps deterministically to high-res active regions and decides which blocks go where.

## A blank [ShaderMaterial] whose [Shader] gets swapped out for every layer of generation.
var shader_material:ShaderMaterial = ShaderMaterial.new()
## The [RandomNumberGenerator] used by this class.
var rng:RandomNumberGenerator = RandomNumberGenerator.new()


## The rendered Land & Sea layer, available for all worlds created. Stored here and requested elsewhere through [Main].
var l0_land_sea:Image
## The rendered Fractal Brownian Motion Layer, available for all worlds created. Stored here and requested elsewhere through [Main].
var l0_fbm:Image
## The rendered Uplift-1 layer, available for all worlds created. Stored here and requested elsewhere through [Main].
var l0_uplift_1:Image
## The rendered Uplift-2 layer, available for all worlds created. Stored here and requested elsewhere through [Main].
var l0_uplift_2:Image
## The rendered Uplift-3 layer, available for all worlds created. Stored here and requested elsewhere through [Main].
var l0_uplift_3:Image

## Range 0-100%, changes continent count and arrangement.
var l0_continent_density:float = 30
## Range 0-100%, percentage of continents to skip. Skipped continent zones become ocean zones.
var l0_continent_skip:float = 70
## Range 0-100%, size of continents.
var l0_continent_size:float = 90

## The seed for which all generation is determined, fed to [member rng].
var input_seed:int

## Core generator function, called exclusively from [Main] on world creation.
func generate(newSeed:int):
	
	input_seed = newSeed
	rng.seed = input_seed
	
	l0_land_sea = await shader_noise("l0_land_sea")
	l0_uplift_1 = await shader_noise("l0_uplift_1")
	l0_uplift_2 = await shader_noise("l0_uplift_2")
	l0_fbm = await shader_noise("l0_fbm")
	l0_uplift_3 = await shader_noise("l0_uplift_3")
	save_png(l0_land_sea, "user://saves/l0_land_sea.png")
	save_png(l0_uplift_1, "user://saves/l0_uplift_1.png")
	save_png(l0_uplift_2, "user://saves/l0_uplift_2.png")
	save_png(l0_fbm, "user://saves/l0_fbm.png")
	save_png(l0_uplift_3, "user://saves/l0_uplift_3.png")

## Returns the maps in a [Dictionary]. Called exclusively from [Main] to access seed data.
func get_maps() -> Dictionary[String, Image]:
	return {
		"l0_land_sea": l0_land_sea,
		"l0_uplift_1": l0_uplift_1,
		"l0_uplift_2": l0_uplift_2,
		"l0_fbm": l0_fbm,
		"l0_uplift_3": l0_uplift_3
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
			init_land_sea()
		"l0_uplift_1":
			init_uplift_1()
		"l0_uplift_2":
			init_uplift_2()
		"l0_fbm":
			init_fbm()
		"l0_uplift_3":
			init_uplift_3()
	await RenderingServer.frame_post_draw
	var texture = $Noise.get_texture()
	var image = texture.get_image()
	return image
	
## Run the land & sea shader.
func init_land_sea():
	shader_material.set_shader(load("res://src/gdscript/worldgen/seedgen/l0_land_sea.gdshader"))
	
	seeds(4)
	
	shader_material.set_shader_parameter("continent_size", 100-l0_continent_size)
	shader_material.set_shader_parameter("continentSkip", l0_continent_skip/100)
	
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
		var value:float = rng.randf()*0.1+(l0_continent_density/100)
		densities.append(value)
	rng.seed = input_seed
	shader_material.set_shader_parameter("continentDensity", Vector3(densities[0], densities[1], densities[2]))
	#print(densities)
	
	$Noise/ColorRect.material = shader_material

## Run the uplift-1 shader.
func init_uplift_1():
	shader_material.set_shader(load("res://src/gdscript/worldgen/seedgen/l0_uplift_1.gdshader"))
	
	seeds(4)
	
	shader_material.set_shader_parameter("cell_density", 100-l0_continent_size)
	shader_material.set_shader_parameter("land_sea", ImageTexture.create_from_image(l0_land_sea))
	
	$Noise/ColorRect.material = shader_material

## Run the uplift-2 shader.
func init_uplift_2():
	shader_material.set_shader(load("res://src/gdscript/worldgen/seedgen/l0_uplift_2.gdshader"))
	
	shader_material.set_shader_parameter("uplift_1", ImageTexture.create_from_image(l0_uplift_1))
	
	$Noise/ColorRect.material = shader_material

## Run the Fractial Brownian Motion shader.
func init_fbm():
	shader_material.set_shader(load("res://src/gdscript/worldgen/seedgen/l0_fbm.gdshader"))
	
	seeds(3)
	
	shader_material.set_shader_parameter("size", (100-l0_continent_size)*2)
	
	$Noise/ColorRect.material = shader_material

## Run the uplift-3 shader.
func init_uplift_3():
	shader_material.set_shader(load("res://src/gdscript/worldgen/seedgen/l0_uplift_3.gdshader"))
	
	shader_material.set_shader_parameter("land_sea", ImageTexture.create_from_image(l0_land_sea))
	shader_material.set_shader_parameter("uplift_2", ImageTexture.create_from_image(l0_uplift_2))
	shader_material.set_shader_parameter("fbm", ImageTexture.create_from_image(l0_fbm))
	
	$Noise/ColorRect.material = shader_material

## Make a seed for quad seed shaders.
func seeds(count:int):
	for i in count:
		@warning_ignore("integer_division")
		rng.seed = input_seed + i
		shader_material.set_shader_parameter("seed" + str(i), rng.randf()*1000)
		#print(rng.randf()*1000)
	rng.seed = input_seed
