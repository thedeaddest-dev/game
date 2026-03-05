shader_type canvas_item;

uniform float wave_amplitude : hint_range(0.0, 0.1) = 0.02;
uniform float wave_frequency : hint_range(0.0, 50.0) = 20.0;
uniform float wave_speed : hint_range(0.0, 10.0) = 2.0;

uniform float pulse_amplitude : hint_range(0.0, 0.5) = 0.05;
uniform float pulse_speed : hint_range(0.0, 10.0) = 2.0;

uniform float fps_rate : hint_range(1.0, 60.0) = 10.0;
uniform vec4 modulate_color : source_color = vec4(1.0);

void fragment() {
	float step_time = mix(TIME, floor(TIME * fps_rate) / fps_rate, float(fps_rate != 60.0));
	float wave = sin(UV.y * wave_frequency + step_time * wave_speed) * wave_amplitude;
	// float wave = sin(UV.y * wave_frequency + TIME * wave_speed) * wave_amplitude;
	// float pulse = 1.0 + sin(TIME * pulse_speed) * pulse_amplitude;
	float pulse = 1.0 + sin(step_time * pulse_speed) * pulse_amplitude;

	vec2 half = vec2(0.5);
	vec2 centered_uv = (UV - half) / pulse + half;

	vec2 distorted_uv = centered_uv + vec2(wave, 0.0);

	vec4 tex_color = texture(TEXTURE, distorted_uv);
	COLOR = vec4(tex_color * modulate_color);
}