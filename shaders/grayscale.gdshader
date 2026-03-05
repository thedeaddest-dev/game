shader_type canvas_item;

void fragment() {
	vec4 base_color = COLOR;
    vec4 tex_color = texture(TEXTURE, UV);
    float brightness = dot(tex_color.rgb, vec3(0.299, 0.587, 0.114));
    COLOR = vec4(brightness, brightness, brightness, tex_color.a);
	COLOR.a *= base_color.a;
}