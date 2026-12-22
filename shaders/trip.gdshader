shader_type canvas_item;
// Efectos de pantalla (modo escritorio): alcohol = doble visión y desenfoque,
// setas = ondas y cambio de tono, MDMA = aberración cromática pulsante,
// cocaína = viñeta con latido, marihuana = tono cálido verdoso, desmayo = negro.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float drunk = 0.0;
uniform float wobble = 0.0;
uniform float hue = 0.0;
uniform float chroma = 0.0;
uniform float vignette = 0.0;
uniform vec3 tint = vec3(1.0);
uniform float tint_amt = 0.0;
uniform float black = 0.0;
uniform float t = 0.0;
uniform float lids = 0.0;

vec3 hue_rot(vec3 c, float h) {
	vec3 k = vec3(0.57735);
	float a = h * 6.2831853;
	float ca = cos(a);
	return c * ca + cross(k, c) * sin(a) + k * dot(k, c) * (1.0 - ca);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	uv += wobble * 0.008 * vec2(sin(uv.y * 14.0 + t * 2.1), cos(uv.x * 11.0 + t * 1.6));
	vec3 c = texture(screen_tex, uv).rgb;
	if (drunk > 0.0) {
		vec2 o = vec2(sin(t * 0.9), cos(t * 0.7)) * 0.014 * drunk;
		c = mix(c, texture(screen_tex, uv + o).rgb, 0.45 * min(drunk * 1.6, 1.0));
		c = mix(c, textureLod(screen_tex, uv, 3.0 * drunk).rgb, 0.45 * drunk);
	}
	if (chroma > 0.0) {
		vec2 o = vec2(chroma * 0.007, 0.0);
		c.r = texture(screen_tex, uv + o).r;
		c.b = texture(screen_tex, uv - o).b;
	}
	c = hue_rot(c, hue);
	c = mix(c, c * tint, tint_amt);
	float d = distance(SCREEN_UV, vec2(0.5));
	c *= 1.0 - clamp(smoothstep(0.3, 0.85, d) * vignette, 0.0, 0.92);
	c *= 1.0 - black;
	if (lids > 0.0) {
		float ly = abs(SCREEN_UV.y - 0.5) * 2.0;
		c *= 1.0 - smoothstep(1.0 - lids, 1.0 - lids + 0.08, ly);
	}
	COLOR = vec4(c, 1.0);
}
