shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float edge_softness : hint_range(0.01, 0.3) = 0.08;

void fragment() {
	vec2 centered_uv = UV - vec2(0.5);
	centered_uv.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float distance_from_center = length(centered_uv);

	// The clear circular opening pulses larger and smaller as it closes.
	float pulse = 0.72 + 0.28 * cos(progress * 6.0 * 6.2831853);
	float circle_radius = 1.2 * (1.0 - progress) * pulse;
	float outside_circle = smoothstep(
		circle_radius - edge_softness,
		circle_radius + edge_softness,
		distance_from_center
	);
	float final_blackout = smoothstep(0.92, 1.0, progress);
	float alpha = mix(outside_circle, 1.0, final_blackout);

	COLOR = vec4(0.0, 0.0, 0.0, alpha);
}
