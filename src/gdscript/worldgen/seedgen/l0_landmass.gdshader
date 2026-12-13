shader_type canvas_item;

uniform sampler2D uplift;
uniform float sea_level;

void fragment() {
	vec4 base_map = texture(uplift, UV);
	float base_value = base_map.x;

	float temp_value;
	if (base_value > sea_level) {
		temp_value = 1.0;
	} else {
		temp_value = 0.0;
	}
	COLOR = vec4(vec3(temp_value), 1.0);
}