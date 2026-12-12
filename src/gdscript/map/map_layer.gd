extends TextureRect

var opacity:float = 100

func _ready() -> void:
	modulate.a = 1
	visible = true

func update_opacity(value:float):
	opacity = value
	modulate.a = opacity/100
	if opacity != 0:
		show()
	else:
		hide()
