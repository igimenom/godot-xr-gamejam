shader_type spatial;
// Esfera alrededor de la cabeza en VR (las capas 2D no se ven en el casco):
// tinte de color, viñeta y fundido a negro.
render_mode unshaded, cull_front, depth_test_disabled, blend_mix, shadows_disabled;

uniform vec4 tint : source_color = vec4(0.0);
uniform float vignette = 0.0;
uniform float black = 0.0;

void fragment() {
	float edge = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float v = smoothstep(0.25, 0.9, edge) * vignette;
	ALBEDO = mix(tint.rgb, vec3(0.0), clamp(v + black, 0.0, 1.0));
	ALPHA = clamp(tint.a + v + black, 0.0, 1.0);
}
