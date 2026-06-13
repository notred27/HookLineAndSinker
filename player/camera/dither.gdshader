shader_type canvas_item;


uniform vec2 pixel_resolution = vec2(1920.0, 1080.0);
uniform float dither_strength = 0.2;
uniform sampler2D screen_texture : hint_screen_texture;

uniform float pixel_size = 2.0;


float bayer(vec2 pos) {
	int x = int(mod(pos.x, 4.0));
	int y = int(mod(pos.y, 4.0));

	int index = x + y * 4;

	float b[16] = float[](
		0.0,  8.0,  2.0, 10.0,
		12.0, 4.0, 14.0, 6.0,
		3.0, 11.0, 1.0, 9.0,
		15.0, 7.0, 13.0, 5.0
	);

	return b[index] / 16.0;
}

void fragment() {

	vec2 uv = SCREEN_UV;

	vec2 pixel_uv = floor(FRAGCOORD.xy / pixel_size) * pixel_size;
	pixel_uv *= SCREEN_PIXEL_SIZE;

	vec3 col = texture(screen_texture, pixel_uv).rgb;

	float d = bayer(FRAGCOORD.xy / 2.0);

	col += (d - 0.5) * dither_strength;

	COLOR = vec4(col, 1.0);
}