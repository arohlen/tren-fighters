shader_type canvas_item;
uniform sampler2D silhouettes : hint_screen_texture, repeat_disable, filter_nearest;

uniform float separation = 0.0;

void fragment() {
	vec2 d = SCREEN_PIXEL_SIZE;
	vec4 body = textureLod(silhouettes, SCREEN_UV, 0.0);
	float edge = max(textureLod(silhouettes, SCREEN_UV + vec2(d.x,0.), 0.).a,
	                 textureLod(silhouettes, SCREEN_UV - vec2(d.x,0.), 0.).a);
	edge = max(edge, max(textureLod(silhouettes, SCREEN_UV + vec2(0.,d.y), 0.).a,
	                     textureLod(silhouettes, SCREEN_UV - vec2(0.,d.y), 0.).a));
	// CanvasGroup supplies premultiplied color. Add ink behind its coverage.
	float ink = edge * (1.0 - body.a) * 0.84;
	float coverage = body.a + ink;
	vec3 pigment = body.rgb + vec3(0.13,0.07,0.17)*ink;
	if (separation > 0.0) {
		vec2 step_px = d * 2.0;
		float rim = max(textureLod(silhouettes, SCREEN_UV + vec2(step_px.x,0.),0.).a,
		                textureLod(silhouettes, SCREEN_UV - vec2(step_px.x,0.),0.).a);
		rim = max(rim, max(textureLod(silhouettes, SCREEN_UV + vec2(0.,step_px.y),0.).a,
		                   textureLod(silhouettes, SCREEN_UV - vec2(0.,step_px.y),0.).a));
		rim *= separation * 0.85 * (1.0-coverage);
		pigment += vec3(1.0,0.92,0.68)*rim;
		coverage += rim;
	}
	COLOR = vec4(pigment/max(coverage,0.001), coverage);
}
