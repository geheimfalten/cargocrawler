shader_type spatial;
render_mode cull_disabled;
global uniform float cut_clock;
varying flat float born;
void vertex() { born = INSTANCE_CUSTOM.x; }
void fragment() {
	float age = max(cut_clock - born, 0.0);
	float heat = exp(-age * 0.75);
	ALBEDO = vec3(0.012);
	ROUGHNESS = 0.7;
	EMISSION = mix(vec3(1.0, 0.13, 0.01), vec3(1.0, 0.8, 0.45), heat) * heat * 5.0;
	ALPHA = 1.0 - smoothstep(40.0, 60.0, age);
}
