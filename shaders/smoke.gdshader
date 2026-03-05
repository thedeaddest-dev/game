shader_type canvas_item;

uniform sampler2D noise_texture;

uniform vec4 smoke_color  = vec4(1.0, 1.0, 1.0, 1.0);

uniform float distortion_speed : hint_range(0.0, 5.0, 0.1) = 0.05;
uniform bool use_vertex_distortion = false;

uniform float radius : hint_range(0.0, 1.0, 0.01) = 0.2;
uniform float softness : hint_range(-1.0, 1.0, 0.01) = -0.3;

uniform bool enable_edge_softness = true;

uniform float edge_sharpness : hint_range(0.01, 2.0, 0.01) = 1.0;

uniform bool enable_movement = true;
uniform float movement_speed : hint_range(0.0, 2.0, 0.001) = 0.1;
uniform vec2 movement_direction = vec2(1.0, 0.0);

float random(vec2 st) {
    return fract(sin(dot(st, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
    if (use_vertex_distortion) {
        VERTEX.x += sin(
            TIME * cos(TIME) * length(random(UV * random(vec2(0.5))))
            * distortion_speed / 3.0
        ) * length(random(UV)) * 50.0;

        VERTEX.y += cos(
            TIME * sin(TIME) * length(random(UV))
            * distortion_speed / 3.0
        ) * length(random(UV)) * 50.0;
    }
}

void fragment() {
    vec2 offset = enable_movement
        ? movement_direction * TIME * movement_speed
        : vec2(0.0);

    vec2 tiled_uv = fract(UV + offset);

    vec4 noise_sample = texture(noise_texture, tiled_uv);

    vec4 base = COLOR;

    vec2 centered_uv = UV - vec2(0.5);
    float dist = length(centered_uv);

    float alpha;
    if (enable_edge_softness) {
        alpha = smoothstep(radius, radius - softness * edge_sharpness, dist);
    } else {
        alpha = step(radius, dist);
    }

    COLOR = vec4(smoke_color.rgb, noise_sample.r);
    COLOR.a *= (1.0 - alpha) * base.a;
}
