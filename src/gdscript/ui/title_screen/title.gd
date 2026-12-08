extends Screen

func _ready():
	super()
	prevScreen = "title_screen"
	$Generate.connect("pressed", generate_pressed)
	$Credits.connect("pressed", credits_pressed)
	$Etc.connect("pressed", etc_pressed)
	
func generate_pressed():
	main.ui_context = "world_creation"
func credits_pressed():
	main.ui_context = "credits"
func etc_pressed():
	main.ui_context = "etc"
