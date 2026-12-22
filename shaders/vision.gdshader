shader_type spatial;
// Esfera alrededor de la cabeza en VR (las capas 2D no se ven en el casco):
// tinte de color, viñeta, párpados entrecerrados (marihuana) y fundido a negro.
render_mode unshaded, cull_front, depth_test_disabled, blend_mix, shadows_disabled;

uniform vec4 tint : source_color = vec4(0.0);
uniform float vignette = 0.0;
uniform float black = 0.0;
uniform float lids = 0.0;

void fragment() {
	float edge = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float v = smoothstep(0.25, 0.9, edge) * vignette;
	float lid = 0.0;
	if (lids > 0.0) {
		vec3 dir = normalize(VERTEX);
		float open = (1.0 - lids) * 0.55;
		lid = smoothstep(open, open + 0.07, abs(dir.y));
	}
	float k = clamp(v + black + lid, 0.0, 1.0);
	ALBEDO = mix(tint.rgb, vec3(0.0), k);
	ALPHA = clamp(tint.a + k, 0.0, 1.0);
}
