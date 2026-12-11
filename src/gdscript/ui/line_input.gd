extends LineEdit

func _process(_delta) -> void:
	$BG.scale.x = scale.x
	$BG.scale.y = scale.y/2
	$BG.position.x = position.x
