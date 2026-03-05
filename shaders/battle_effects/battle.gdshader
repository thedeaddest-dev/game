shader_type canvas_item;

uniform sampler2D overlay_image;
uniform float transparency : hint_range(0.0, 1.0) = 0.0;
uniform vec2 offset = vec2(0.0, 0.0);
uniform float rotation : hint_range(-3.14159, 3.14159) = 0.0;
uniform vec2 blurs = vec2(0.01, 0.01); // Controls the blur intensity
uniform vec2 overlay_scale = vec2(1.0, 1.0); // Scale uniform to control tiling
uniform bool disable_tiling = false; // New uniform to control tiling behavior

void fragment() {
    // Save original transparency
    vec4 base_color_save = COLOR;

    float kernel[25];
    kernel[0] = 1.0; kernel[1] = 4.0; kernel[2] = 7.0; kernel[3] = 4.0; kernel[4] = 1.0;
    kernel[5] = 4.0; kernel[6] = 16.0; kernel[7] = 26.0; kernel[8] = 16.0; kernel[9] = 4.0;
    kernel[10] = 7.0; kernel[11] = 26.0; kernel[12] = 41.0; kernel[13] = 26.0; kernel[14] = 7.0;
    kernel[15] = 4.0; kernel[16] = 16.0; kernel[17] = 26.0; kernel[18] = 16.0; kernel[19] = 4.0;
    kernel[20] = 1.0; kernel[21] = 4.0; kernel[22] = 7.0; kernel[23] = 4.0; kernel[24] = 1.0;

    // Normalize the kernel weights
    float kernel_sum = 273.0; // Sum of all weights

    // Sample texture with Gaussian weights
    vec4 color = vec4(0.0);
    int index = 0;
    for (int y = -2; y <= 2; y++) {
        for (int x = -2; x <= 2; x++) {
            color += texture(TEXTURE, UV + vec2(float(x) * blurs.x, float(y) * blurs.y)) * kernel[index];
            index++;
        }
    }

    // Normalize the color
    color /= kernel_sum;

    // Save blurred texture as base color
    vec4 base_color = color;

    // Calculate the rotation matrix
    float cos_theta = cos(rotation);
    float sin_theta = sin(rotation);
    mat2 rotation_matrix = mat2(vec2(cos_theta, sin_theta), vec2(-sin_theta, cos_theta));

    // Scale, rotate, and offset the UV coordinates for tiling the overlay
    vec2 tiled_uv = UV * overlay_scale;  // Scale UV for tiling
    vec2 uv2 = (tiled_uv - 0.5) * rotation_matrix + 0.5 + offset;

    // Disable tiling by clamping UV coordinates
    if (disable_tiling) {
        uv2 = clamp(uv2, vec2(0.0), vec2(1.0));
    } else {
        uv2 = fract(uv2); // Allow tiling with wrapping behavior
    }

    // Sample the overlay image
    // Sample the overlay image
    vec4 overlay_color = texture(overlay_image, uv2);
    overlay_color.a *= transparency; // Apply transparency directly to the overlay alpha

    // Mix the base color and the overlay color without modifying base alpha
    vec4 mixed_color = mix(base_color, overlay_color, overlay_color.a);

    // Preserve the base color's alpha
    mixed_color.a = base_color_save.a;

    // Set the final color
    COLOR = mixed_color;
}