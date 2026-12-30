shader_type canvas_item;

// Fixed atmospheric tint. Preserve opacity at overlapping joints.
void fragment() {
	COLOR.rgb = mix(COLOR.rgb, vec3(0.88, 0.66, 0.51), 0.10);
}
