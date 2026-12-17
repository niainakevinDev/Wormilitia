shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, 0.80);
	c = (c - 0.5) * 1.12 + 0.5;
	c *= vec3(1.02, 1.0, 0.96);
	COLOR = vec4(c, 1.0);
}
