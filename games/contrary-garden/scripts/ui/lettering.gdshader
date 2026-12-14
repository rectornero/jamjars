shader_type canvas_item;
// Contrary Garden lettering (type thread, 14 Dec 2026). Shared by every screen that draws text.
// Draws that are not lettering pass through untouched. A lettering face is drawn by
// scripts/ui/lettering.gd with a marker colour: r = 1/255 (the marker), g = ramp row / 255,
// b = cap height in px / 255, a = alpha. The draw is offset with draw_set_transform so local
// y = 0 is the top of the capitals and y = cap is the baseline; the ramp runs over that span.

uniform sampler2D ramps : filter_linear, repeat_disable;
uniform float rows = 64.0;
uniform float shimmer = 1.0;

varying float v_row;
varying float v_t;
varying float v_sweep;
varying float v_shine;

void vertex() {
	v_row = -1.0;
	if (abs(COLOR.r - 1.0 / 255.0) < 0.0012) {
		float k = floor(COLOR.g * 255.0 + 0.5);
		float cap = max(floor(COLOR.b * 255.0 + 0.5), 4.0);
		v_shine = k >= 128.0 ? 1.0 : 0.0;
		v_row = mod(k, 128.0);
		v_t = VERTEX.y / cap;
		vec2 w = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
		v_sweep = w.x + w.y * 0.45;
	}
}

void fragment() {
	if (v_row >= 0.0) {
		vec3 c = texture(ramps, vec2(clamp(v_t, 0.0, 1.0) * 0.96 + 0.02, (v_row + 0.5) / rows)).rgb;
		if (v_shine > 0.5 && shimmer > 0.5) {
			// a slow diagonal glint that crosses key words every few seconds
			float p = mod(v_sweep - TIME * 260.0, 1400.0);
			float g = 1.0 - smoothstep(0.0, 34.0, abs(p - 60.0));
			c = mix(c, vec3(1.0, 0.98, 0.94), g * 0.75);
		}
		COLOR = vec4(c, COLOR.a);
	}
}
