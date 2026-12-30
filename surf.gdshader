shader_type canvas_item;
render_mode unshaded;
uniform float seconds;
uniform float sparkle;
varying vec2 world;
void vertex() { world = VERTEX; }

float hash(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031,0.1030,0.0973));
	v += dot(v,v.yzx + 33.33);
	return fract((v.x+v.y)*v.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),
	           mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}

void fragment() {
	float x = world.x;
	float y = world.y;
	float t = seconds;
	float depth = clamp((y-430.0)/100.0,0.0,1.0);
	float swell = sin(0.042*x+t*1.27)+0.48*sin(0.094*x-t*1.61);
	float z = y + swell * (0.6+depth);
	// Long swells shoal into short broken crests, then retreat on the sand.
	float chop = noise(vec2(x*0.047+t*0.52,z*0.38-t*1.5));
	float ripples = noise(vec2(x*0.13-t*0.94,z*0.77-t*1.82));
	float phase = z*0.27 - t*1.85 + sin(x*0.019+t*0.69)*0.63 + chop*0.7;
	float light = sin(phase)+0.43*sin(z*0.84-t*4.2+x*0.052);
	vec3 sea = mix(vec3(0.055,0.51,0.6),vec3(0.28,0.81,0.77),depth);
	sea += light*0.026 + (chop-0.42)*0.079 + ripples*0.024;
	float sun = 1.0-smoothstep(0.0,114.0,abs(x-1184.0+swell*19.0));
	float glint = smoothstep(0.71,0.87,ripples*0.63+chop*0.37+sun*0.21);
	sea = mix(sea, vec3(1.,0.94,0.72),sun*0.23+glint*0.64*sparkle);
	float breaker = sin(phase+0.7)+0.36*chop+0.18*ripples;
	float froth = smoothstep(1.11,1.35,breaker)*smoothstep(471.,508.,y);
	float shore = 522.+2.6*swell+3.4*sin(0.021*x-1.6*t)+ripples*2.;
	float wash = smoothstep(shore-12.,shore,y+chop*7.);
	sea = mix(sea,vec3(1.,0.959,0.812),max(froth,wash*0.92));
	float blend = smoothstep(448.,458.,y)*(1.-smoothstep(shore-2.,shore+2.,y));
	if(x>785.) {
		blend *= 0.62;
		blend += 0.6*smoothstep(430.,444.,y)*(1.-smoothstep(448.,458.,y));
	}
	// Respect the plate's rack, bystanders and barbell.
	if(x>1010.) blend *= 1.-smoothstep(491.,505.,y);
	else if(x>890.) blend *= 1.-smoothstep(469.,478.,y);
	else if(x>785.) blend *= 1.-smoothstep(508.,517.,y);
	COLOR = vec4(sea,blend);
}
