shader_type canvas_item;
varying vec2 local_pos;
void vertex() {
	local_pos = VERTEX;
}
void fragment() {
	// Keep team colors while grading the lower silhouette into cool shade.
	float sun = smoothstep(0.0, 76.0, -local_pos.y + 0.65 * local_pos.x);
	vec3 shade = COLOR.rgb * vec3(0.80, 0.77, 0.89);
	vec3 lit = COLOR.rgb * vec3(1.09, 1.01, 0.94) + vec3(0.065, 0.035, 0.008);
	COLOR.rgb = mix(shade, lit, sun);
}
