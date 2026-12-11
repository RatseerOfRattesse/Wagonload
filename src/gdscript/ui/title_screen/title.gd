extends Screen

func _init() -> void:
	super("title_screen")

func _ready():
	super()
	$Generate.connect("pressed", generate_pressed)
	$Credits.connect("pressed", credits_pressed)
	$Etc.connect("pressed", etc_pressed)
	
func generate_pressed():
	main.ui_context = "world_creation"
func credits_pressed():
	main.ui_context = "credits"
func etc_pressed():
	main.ui_context = "etc"
