shader_type canvas_item;

uniform float continent_size = 10.0;
uniform float seed1 = 1.0;
uniform float seed2 = 1.0;
uniform float seed3 = 1.0;
uniform float seed4 = 1.0;

uniform sampler2D continents;
uniform sampler2D fbm;

vec2 makeShitUp(vec2 p) {
	p = vec2(dot(p, vec2(seed1, seed2)), dot(p, vec2(seed3, seed4)));
	return -1.0 + 2.0 * fract(sin(p));
}

void fragment() {
	vec2 st = UV * continent_size;
	vec2 current_cell = floor(st);
	vec2 local_coords = fract(st);
	
	float min_dist = 1.0;
	vec2 winning_cell_id = vec2(0.0);
	
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 neighbor_offset = vec2(float(x), float(y));
			vec2 point = makeShitUp(current_cell + neighbor_offset);
			
			vec2 diff = neighbor_offset + 0.5 + 0.5 * sin(point) - local_coords;
			float dist = length(diff);

			if (dist < min_dist) {
				min_dist = dist;
				winning_cell_id = current_cell + neighbor_offset;
			}
		}
	}
	vec4 base_value = vec4(vec3(1.0-min_dist*1.2), 1.0); //completed dist calculations!
	
	//INVERT BASED ON LAND & SEA continents_map
	vec4 inverted = vec4(1.0 - base_value.rgb, base_value.a); 
	
	vec4 continents_map = texture(continents, UV);
	float value = continents_map.x; // we're grayscale, thats unnecessary -> dot(continents_map.rgb, vec3(0.299, 0.587, 0.114)); <- save this snippet for later i dont wanna look up these numbers again
	vec4 fbm_map = texture(fbm, UV);
	float fbm_value = fbm_map.x;
	float temp_value;
	if (value == 1.0) {
		temp_value = max(base_value.x, 0.5);
		//temp_value = temp_value-((fbm_value/2.0)*temp_value);
	} else {
		temp_value = max(temp_value, 0);
		temp_value = min(inverted.x, 0.3);
		//temp_value = temp_value-(fbm_value/1.0)*temp_value;
	}
	//temp_value = max(temp_value, 0.35); Water level check
	COLOR = vec4(vec3(temp_value), 1.0);
}