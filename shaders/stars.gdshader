shader_type canvas_item;

uniform float anim_speed : hint_range(-5.0, 5.0) = 0.0;
uniform float star_brightness : hint_range(0.0, 0.5) = 0.05;
uniform float dust : hint_range(0.0, 0.25) = 0.125;
uniform float dist_fade : hint_range(0.0, 1.0) = 0.35;

uniform float pixelation : hint_range(50, 1000) = 1000.0;
uniform int quantization_levels : hint_range(1, 256) = 256;

uniform vec3 dust_color : source_color = vec3(0.0, 55.0, 75.0);
uniform float saturation : hint_range(0.0, 1.0) = 1.0;

uniform float layers : hint_range(1.0, 9.0) = 7.0;
uniform int iterations : hint_range(1, 16) = 12;

const float formuparam2 = 0.79;
const float zoom = 1.0;
const float tile = 0.850;
const float stepsize = 0.29;

const float weightLUT[6] = float[6](1.0, 0.87, 0.74, 0.63, 0.53, 0.45);

float field(in vec3 p) {
    float strength = 7.0 + 0.03 * log(1e-6 + fract(sin(TIME) * 373.11));
    float accum = 0.0;
    float prev = 0.0;
    float tw = 0.0;

    for (int i = 0; i < 6; ++i) {
        float mag = dot(p, p);
        p = abs(p) / mag + vec3(-0.5,
                                -0.8 + 0.1 * sin(-TIME * 0.1 + 2.0),
                                -1.1 + 0.3 * cos(TIME * 0.3));

        float diff = abs(mag - prev);
        float approx = diff * diff * sqrt(diff);

        float w = weightLUT[i];
        accum += w * exp(-strength * approx);
        tw += w;
        prev = mag;
    }
    return max(0.0, 5.0 * accum / tw - 0.7);
}

vec3 quantizeColor(vec3 color, int levels) {
    float flevels = float(levels);
    return floor(color * flevels) / flevels;
}

vec2 pixelate(vec2 uv) {
    return (pixelation < 1000.0) ? floor(uv * pixelation) / pixelation : uv;
}

void fragment() {
    vec2 uv2 = pixelate(FRAGCOORD.xy / vec2(512.0));
    vec2 uvs = uv2 * vec2(512.0) / 512.0;

    float time = TIME;
    float speed = anim_speed;
    float formuparam = formuparam2;

    vec2 uv = uvs;
    float a_xz = 0.9;
    float a_yz = -0.6;
    float a_xy = 0.9 + time * 0.009;

    float cxz = cos(a_xz), sxz = sin(a_xz);
    float cyz = cos(a_yz), syz = sin(a_yz);
    float cxy = cos(a_xy), sxy = sin(a_xy);

    mat2 rot_xz = mat2(vec2(cxz, -sxz), vec2(sxz, cxz));
    mat2 rot_yz = mat2(vec2(cyz, -syz), vec2(syz, cyz));
    mat2 rot_xy = mat2(vec2(cxy, -sxy), vec2(sxy, cxy));


    vec3 dir = vec3(uv * zoom, 1.0);
    vec3 from = vec3(0.0);

    from.x += cos(0.01 * time) + 0.001 * time;
    from.y += sin(0.01 * time) + 0.001 * time;
    from.z += 0.003 * time;

    dir.xy *= rot_xy;
    vec3 forward = vec3(0.0, 0.0, 1.0);
    forward.xy *= rot_xy;
    dir.xz *= rot_xz;
    forward.xz *= rot_xz;
    dir.yz *= rot_yz;
    forward.yz *= rot_yz;

    from.xy *= -1.0 * rot_xy;
    from.xz *= rot_xz;
    from.yz *= rot_yz;

    float parallax = (time - 3311.0) * speed * 0.1;
    from += forward * parallax;
    float sampleShift = mod(parallax, stepsize);

    float zoffset = -sampleShift;
    sampleShift /= stepsize;

    float s = 0.24;
    float s3 = s + stepsize * 0.5;
    vec3 v = vec3(0.0);
    vec3 backCol2 = vec3(0.0);

    for (float r = 0.0; r < layers; r++) {
        vec3 p2 = from + (s + zoffset) * dir;
        vec3 p3 = from + (s3 + zoffset) * dir;

        p2 = abs(vec3(tile) - mod(p2, vec3(tile * 2.0)));
        p3 = abs(vec3(tile) - mod(p3, vec3(tile * 2.0)));
        float t3 = field(p3);

        float pa = 0.0;
        float a = 0.0;
        for (int i = 0; i < iterations; i++) {
            float len_p2 = length(p2);
            p2 = abs(p2) / dot(p2, p2) - formuparam;
            float D = abs(len_p2 - pa);
            a += (i > 7) ? min(12.0, D) : D;
            pa = len_p2;
        }

        a *= a * a;
        float s1 = s + zoffset;
        float fade = pow(dist_fade, max(0.0, r - sampleShift));
        v += fade;

        if (r == 0.0) fade *= (1.0 - sampleShift);
        if (r == layers - 1.0) fade *= sampleShift;

        float brightness = 1.0;
        float t3pow2 = t3 * t3;
        float t3pow3 = t3pow2 * t3;

        vec3 starColor = dust_color * brightness *
                         vec3(1.8 * t3pow3, 1.4 * t3pow2, t3) * fade;

        v += vec3(s1, s1 * s1, s1 * s1 * s1 * s1) * a * star_brightness * fade;
        backCol2 += starColor;

        s += stepsize;
        s3 += stepsize;
    }

    v = mix(vec3(length(v)), v, saturation);
    backCol2 = mix(vec3(length(backCol2)), backCol2, saturation);

    vec3 finalColor = v * 0.01 + backCol2 * dust * saturation;
    finalColor = quantizeColor(finalColor, quantization_levels);

    COLOR = vec4(finalColor, 1.0);
}
