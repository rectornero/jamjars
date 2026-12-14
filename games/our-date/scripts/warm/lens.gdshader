shader_type canvas_item;
// Depth B (prototype, 14 Dec): the room behind her goes soft and a little dimmer, like a lens focused on her.
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform float radius = 2.2;

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * radius * amount;
	vec3 acc = vec3(0.0);
	float wsum = 0.0;
	for (int i = 0; i < 24; i++) {
		float a = float(i) * 2.39996;
		float r = sqrt(float(i) + 0.5) / 4.9;
		vec2 o = vec2(cos(a), sin(a)) * r;
		acc += texture(screen_tex, SCREEN_UV + o * px * 3.0).rgb;
		wsum += 1.0;
	}
	vec3 c = acc / wsum;
	c = mix(c, c * vec3(0.86, 0.84, 0.9), amount);
	COLOR = vec4(c, 1.0);
}
