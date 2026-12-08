class_name SeedGenerator
extends Node
## An engine that creates a world-size heightmap, temperature map, humidity map, and biome map.
##
## These map images are then stored into the save folder and preloaded on loading a save. From there, the [WorldGenerator] upscales noisemaps deterministically to high-res active regions and decides which blocks go where.

@onready var worley = $WorleyNoise
@onready var worleyRect = $WorleyNoise/ColorRect
@onready var voronoi = $VoronoiNoise
@onready var voronoiRect = $VoronoiNoise/ColorRect

var noise = FastNoiseLite.new()
var rng = RandomNumberGenerator.new()

var heightmap:Image
var temp_map:Image
var humidity_map:Image
var biome_map:Image

var l0_worley:Image
var l0_voronoi:Image

## Core generator function.
func generate(inputSeed:int):
	rng.seed = inputSeed
	
	l0_worley = await shader_noise(worleyRect, worley, inputSeed)
	l0_voronoi = await shader_noise(voronoiRect, voronoi, inputSeed)
	save_png(l0_worley, "user://saves/worley.png")
	save_png(l0_voronoi, "user://saves/voronoi.png")

func get_maps() -> Array[Image]:
	return [l0_worley, l0_voronoi]

func save_png(image:Image, path:String):
	var error : Error = image.save_png(path)
	if error == OK:
		print("OK")
	else:
		print("ERROR: ", error)

func shader_noise(rect:ColorRect, viewport:SubViewport, inputSeed:int) -> Image:
	var material:ShaderMaterial = rect.material
	if material:
		for i in 4:
			@warning_ignore("integer_division")
			rng.seed = inputSeed + i
			material.set_shader_parameter("seed" + str(i), rng.randf()*1000)
			#print(rng.randf()*1000)
		rng.seed = inputSeed
	await RenderingServer.frame_post_draw
	var texture = viewport.get_texture()
	var image = texture.get_image()
	return image
