class_name WGVSlider
extends WGVProgressBar

func _ready() -> void:
	super()
	$VSlider.size.y = size.y
	$VSlider.max_value = max_value
	
func _on_value_changed(val: float) -> void:
	value = 100-val

func changeVal(val: float):
	value = val
	$VSlider.value = max_value-val
