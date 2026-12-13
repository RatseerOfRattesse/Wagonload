shader_type canvas_item;

uniform sampler2D uplift_2;
uniform sampler2D land_sea;
uniform sampler2D fbm;

void fragment() {
	float base_value = texture(uplift_2, UV).x;
	
	vec4 land_sea_map = texture(land_sea, UV);
	float land_sea_value = land_sea_map.x;
	
	vec4 fbm_map = texture(fbm, UV);
	float fbm_value = fbm_map.x;
	float temp_value;
	if (land_sea_value == 1.0) {
		temp_value = base_value-((fbm_value/2.0)*base_value);
	} else {
		temp_value = base_value-(fbm_value/1.0)*base_value;
	}
	temp_value = max(temp_value, 0.35);// Water level check
	COLOR = vec4(vec3(temp_value), 1.0);
}