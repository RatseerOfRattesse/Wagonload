shader_type canvas_item;

void fragment() {
	vec4 original_colour = texture(TEXTURE, UV);
	
	float x_distance = min(UV.x, 1.0-UV.x);
	float y_distance = min(UV.y, 1.0-UV.y);
	float distance = min(x_distance, y_distance);
	
	float factor = pow(smoothstep(0.0, 0.1, distance), 0.25);
	COLOR = vec4(COLOR.x+0.1, COLOR.y+0.05, COLOR.z+0.025, COLOR.w);
	COLOR.a *= factor;
}
