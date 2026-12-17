shader_type canvas_item;

uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform vec2 map_px = vec2(1024.0, 512.0);
uniform vec3 grass_a = vec3(0.4, 0.8, 0.22);
uniform vec3 grass_b = vec3(0.25, 0.55, 0.15);
uniform vec3 dirt_a = vec3(0.6, 0.4, 0.22);
uniform vec3 dirt_b = vec3(0.36, 0.22, 0.12);
uniform vec3 rock = vec3(0.5, 0.5, 0.55);
uniform vec3 scorch_col = vec3(0.08, 0.06, 0.05);
uniform vec3 outline_col = vec3(0.1, 0.07, 0.04);
uniform float metal = 0.0;
uniform float brick = 0.0;

void fragment() {
	vec4 s = texture(TEXTURE, UV);
	float a = smoothstep(0.35, 0.65, s.r);
	if (a < 0.02) {
		COLOR = vec4(0.0);
	} else {
		vec2 px = 1.0 / map_px;
		float air = 0.0;
		for (int i = 1; i <= 6; i++) {
			float m = texture(TEXTURE, UV - vec2(0.0, float(i) * px.y)).r;
			air = max(air, (1.0 - m) * (1.0 - float(i - 1) / 6.0));
		}
		float edge = 0.0;
		edge = max(edge, 1.0 - texture(TEXTURE, UV + vec2(px.x * 1.3, 0.0)).r);
		edge = max(edge, 1.0 - texture(TEXTURE, UV - vec2(px.x * 1.3, 0.0)).r);
		edge = max(edge, 1.0 - texture(TEXTURE, UV + vec2(0.0, px.y * 1.3)).r);
		edge = max(edge, 1.0 - texture(TEXTURE, UV - vec2(0.0, px.y * 1.3)).r);
		vec2 wp = UV * map_px;
		float n = texture(noise_tex, wp * 0.012).r;
		float n2 = texture(noise_tex, wp * 0.06).r;
		vec3 col = mix(dirt_a, dirt_b, n);
		col *= (1.0 - 0.3 * UV.y);
		col = mix(col, rock, smoothstep(0.62, 0.75, n2) * 0.8);
		col *= 1.0 - 0.1 * step(0.5, fract(wp.y * 0.08 + n * 2.0));
		float gmask = smoothstep(0.1, 0.45, air);
		vec3 gr = mix(grass_b, grass_a, n2);
		gr = mix(gr, grass_a, smoothstep(0.45, 0.9, air));
		if (metal > 0.5) {
			vec2 g = fract(wp / vec2(10.0, 6.0));
			float line = max(step(g.x, 0.07), step(g.y, 0.1));
			col = mix(dirt_a, dirt_b, 0.5 * step(0.5, fract(floor(wp.y / 6.0) * 0.5)) + n * 0.4);
			col *= 1.0 - 0.3 * line;
			col += (1.0 - smoothstep(0.1, 0.2, length(g - vec2(0.5, 0.5)))) * 0.12;
			float st = step(0.5, fract((wp.x + wp.y) / 8.0));
			gr = mix(grass_a, grass_b, st);
		}
		if (brick > 0.5) {
			vec2 g = wp / vec2(10.0, 5.0);
			float row = floor(g.y);
			g.x += mod(row, 2.0) * 0.5;
			vec2 f = fract(g);
			float mortar = max(step(f.x, 0.07), step(f.y, 0.14));
			float bn = texture(noise_tex, vec2(floor(g.x), row) * 0.05).r;
			col = mix(dirt_a, dirt_b, bn) * (0.85 + 0.3 * bn);
			col *= 1.0 - 0.4 * mortar;
		}
		col = mix(col, gr, gmask);
		col = mix(col, scorch_col, s.g * 0.85);
		col = mix(col, outline_col, smoothstep(0.1, 0.6, edge));
		float lum = dot(col, vec3(0.299, 0.587, 0.114));
		col = mix(vec3(lum), col, 0.85);
		col = (col - 0.5) * 1.08 + 0.5;
		COLOR = vec4(col, a);
	}
}
