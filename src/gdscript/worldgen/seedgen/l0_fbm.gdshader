shader_type canvas_item;

uniform float seed1 = 1.0;
uniform float seed2 = 1.0;
uniform float seed3 = 1.0;

uniform float size = 20.0;

//Thanks to https://godotshaders.com/snippet/fractal-brownian-motion-fbm/
float random(vec2 uv) {
    return fract(sin(dot(uv.xy,
        vec2(seed1, seed2))) *
            seed3);
}

float noise(vec2 uv) {
    vec2 uv_index = floor(uv);
    vec2 uv_fract = fract(uv);

    // Four corners in 2D of a tile
    float a = random(uv_index);
    float b = random(uv_index + vec2(1.0, 0.0));
    float c = random(uv_index + vec2(0.0, 1.0));
    float d = random(uv_index + vec2(1.0, 1.0));

    vec2 blur = smoothstep(0.0, 1.0, uv_fract);

    return mix(a, b, blur.x) +
            (c - a) * blur.y * (1.0 - blur.x) +
            (d - b) * blur.x * blur.y;
}

float fbm(vec2 uv) {
    int octaves = 6;
    float amplitude = 0.5;
    float frequency = size;
	float value = 0.0;
	
    for(int i = 0; i < octaves; i++) {
        value += amplitude * noise(frequency * uv);
        amplitude *= 0.5;
        frequency *= 2.0;
    }
    return value;
}

void fragment() {
	COLOR = vec4(vec3(fbm(UV)), 1.0);
}
