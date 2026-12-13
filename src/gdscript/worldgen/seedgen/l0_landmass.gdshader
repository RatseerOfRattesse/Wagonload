shader_type canvas_item;

uniform sampler2D uplift_3;

void fragment() {
	float base_value = texture(uplift_3, UV).x;

	float temp_value;
	if (base_value > 0.35) {
		temp_value = 1.0;
	} else {
		temp_value = 0.0;
	}
	
	COLOR = vec4(vec3(temp_value), 1.0);
}