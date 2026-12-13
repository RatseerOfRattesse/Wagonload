//Very thanks to FencerDevLog for this shader tech - https://www.youtube.com/channel/UC6jIGk_OoPy_H52apKLbk1g

shader_type canvas_item;

uniform float edge_threshold : hint_range(0.01, 1.0) = 0.1;
uniform float blend_strength : hint_range(0.0, 1.0) = 1.0;
uniform float blur_radius : hint_range(1.0, 32.0) = 16.0;
uniform int blur_quality : hint_range(1, 4) = 4;

uniform sampler2D uplift_1;

float luminance(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 px = 1.0 / vec2(textureSize(uplift_1, 0));
	vec4 center = texture(uplift_1, UV);

	// Sobel edge detection (also scaled slightly so wide blurs detect thicker transitions)
	vec2 edge_px = px * max(1.0, blur_radius * 0.25);
	float tl = luminance(texture(uplift_1, UV + vec2(-edge_px.x, -edge_px.y)).rgb);
	float t  = luminance(texture(uplift_1, UV + vec2( 0.0,       -edge_px.y)).rgb);
	float tr = luminance(texture(uplift_1, UV + vec2( edge_px.x, -edge_px.y)).rgb);
	float l  = luminance(texture(uplift_1, UV + vec2(-edge_px.x,  0.0)).rgb);
	float r  = luminance(texture(uplift_1, UV + vec2( edge_px.x,  0.0)).rgb);
	float bl = luminance(texture(uplift_1, UV + vec2(-edge_px.x,  edge_px.y)).rgb);
	float b  = luminance(texture(uplift_1, UV + vec2( 0.0,        edge_px.y)).rgb);
	float br = luminance(texture(uplift_1, UV + vec2( edge_px.x,  edge_px.y)).rgb);

	float gx = -tl - 2.0 * l - bl + tr + 2.0 * r + br;
	float gy = -tl - 2.0 * t - tr + bl + 2.0 * b + br;
	float edge = length(vec2(gx, gy));

	float edge_mask = smoothstep(edge_threshold, edge_threshold + 0.25, edge) * blend_strength;

	// Multi-ring radial blur
	vec4 blurred = center;
	float total_weight = 1.0;
	const int DIRECTIONS = 12;

	for (int ring = 1; ring <= blur_quality; ring++) {
		float ring_frac = float(ring) / float(blur_quality);
		float radius = blur_radius * ring_frac;
		// Weight inner samples higher than outer samples (Gaussian-like falloff)
		float weight = 1.0 - (ring_frac * 0.5);

		for (int i = 0; i < DIRECTIONS; i++) {
			float angle = float(i) * (TAU / float(DIRECTIONS));
			vec2 offset = vec2(cos(angle), sin(angle)) * px * radius;
			blurred += texture(uplift_1, UV + offset) * weight;
			total_weight += weight;
		}
	}

	blurred /= total_weight;
	COLOR = mix(center, blurred, edge_mask);
}
