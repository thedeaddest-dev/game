shader_type canvas_item;

uniform float intensity : hint_range(0.0, 5.0) = 0.0;
uniform bool flip_horizontal = false;
uniform bool flip_vertical = false;

void fragment() {
    float distortion = 1.0 - UV.x * intensity;
    distortion = max(distortion, 0.01);
    float avg_scale = 1.0;
    avg_scale = max(avg_scale, 0.01);
    float final_scale = distortion / avg_scale;
    vec2 centered_uv = (UV - vec2(0.5)) / final_scale + vec2(0.5);
    if (flip_horizontal) {
        centered_uv.x = 1.0 - centered_uv.x;
    }
    if (flip_vertical) {
        centered_uv.y = 1.0 - centered_uv.y;
    }

    if (centered_uv.x < 0.0 || centered_uv.x > 1.0 || centered_uv.y < 0.0 || centered_uv.y > 1.0) {
        discard;
    }
    vec4 new_texture = texture(TEXTURE, centered_uv);
    COLOR = vec4(new_texture.rgb,new_texture.a * COLOR.a);
}
