// @uniform float threshold : hint_range(0.0, 1.0, 0.01) = 0.0;


vec4 apply_effect(
	sampler2D source_texture,
	vec2 uv,
	sampler2D selection,
	float threshold,
) {
	// Get color from the sprite texture at the current pixel we are rendering
	vec4 original_color = texture(source_texture, uv);
	vec4 selection_color = texture(selection, uv);
	vec4 col = original_color;
	if (col.a > threshold)
		col.a = 1.0;
	else
		col.a = 0.0;

	vec4 output = mix(original_color, col, selection_color.a);
	return output;
}
