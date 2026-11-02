shader_type canvas_item;

uniform float cell_density = 10.0;
uniform float seed1 = 1.0;
uniform float seed2 = 1.0;
uniform float seed3 = 1.0;
uniform float seed4 = 1.0;

vec2 makeShitUp(vec2 p) {
	p = vec2(dot(p, vec2(seed1, seed2)), dot(p, vec2(seed3, seed4)));
	return -1.0 + 2.0 * fract(sin(p));
}

vec3 hash32(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(443.8975, 397.2973, 491.1871));
	p3 += dot(p3, p3.yzx + 19.19);
	vec3 temp = fract((p3.xxy + p3.yzz) * p3.zyx);
	return vec3(dot(temp, vec3(0.299, 0.587, 0.114)));
}

void fragment() {
	vec2 st = UV * cell_density;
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
	COLOR = vec4(hash32(winning_cell_id), 1.0);
}
