shader_type canvas_item;
render_mode unshaded; 

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	vec4 original_colour = texture(screen_texture, SCREEN_UV);
	
	float x_distance = min(UV.x, 1.0-UV.x);
	float y_distance = min(UV.y, 1.0-UV.y);
	float distance = min(x_distance, y_distance);
	
	float factor = pow(smoothstep(0.0, 0.1, distance), 1);
	COLOR = original_colour;
	COLOR.a *= factor;
}
