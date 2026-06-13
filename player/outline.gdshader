shader_type spatial;

uniform sampler2D albedo_texture : source_color;
uniform float outline_width : hint_range(0.0, 10.0, 0.1) = 5.0;

float fresnel_term(float amount, vec3 normal, vec3 view_dir)
{
	return pow(
		1.0 - clamp(dot(normalize(normal), normalize(view_dir)), 0.0, 1.0),
		amount
	);
}

void fragment()
{
	vec3 tex = texture(albedo_texture, UV).rgb;

	float rim = step(
		0.5,
		fresnel_term(outline_width, NORMAL, VIEW)
	);

	ALBEDO = mix(tex, vec3(0.0), rim);
}