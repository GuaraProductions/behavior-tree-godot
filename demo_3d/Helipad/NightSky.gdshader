shader_type sky;

uniform vec3 sky_top_color : source_color = vec3(0.018, 0.032, 0.075);
uniform vec3 sky_horizon_color : source_color = vec3(0.055, 0.085, 0.15);
uniform vec3 ground_color : source_color = vec3(0.01, 0.012, 0.018);
uniform vec3 moon_direction = vec3(0.18, 0.32, -0.93);
uniform float star_density : hint_range(0.95, 0.999) = 0.988;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float h = clamp(dir.y, 0.0, 1.0);
	vec3 col = mix(sky_horizon_color, sky_top_color, pow(h, 0.55));
	if (dir.y < 0.0) {
		col = mix(sky_horizon_color, ground_color, clamp(-dir.y * 4.0, 0.0, 1.0));
	}

	// Stars in upper hemisphere
	if (dir.y > 0.04) {
		vec3 cell = floor(dir * 260.0);
		float n = hash(cell);
		if (n > star_density) {
			float brightness = smoothstep(star_density, 1.0, n);
			float twinkle = 0.7 + 0.3 * sin(TIME * 2.5 + n * 100.0);
			col += vec3(0.85, 0.92, 1.0) * brightness * twinkle * smoothstep(0.04, 0.25, dir.y) * 2.4;
		}
	}

	// Subtle moon disc + halo
	vec3 mdir = normalize(moon_direction);
	float mdot = max(dot(dir, mdir), 0.0);
	col += vec3(0.35, 0.48, 0.72) * pow(mdot, 28.0) * 0.65;
	col += vec3(0.95, 0.97, 1.0) * smoothstep(0.9982, 0.9991, mdot) * 2.2;

	COLOR = col;
}
