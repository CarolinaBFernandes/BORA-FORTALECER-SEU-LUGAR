
shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear;

uniform float intensidade : hint_range(0.0, 8.0) = 5.0;
uniform float nevoa : hint_range(0.0, 1.0) = 0.30;

void fragment() {
    vec2 pixel = SCREEN_PIXEL_SIZE * intensidade;

    vec4 cor = texture(SCREEN_TEXTURE, SCREEN_UV) * 4.0;

    cor += texture(SCREEN_TEXTURE, SCREEN_UV + vec2(pixel.x, 0.0));
    cor += texture(SCREEN_TEXTURE, SCREEN_UV - vec2(pixel.x, 0.0));
    cor += texture(SCREEN_TEXTURE, SCREEN_UV + vec2(0.0, pixel.y));
    cor += texture(SCREEN_TEXTURE, SCREEN_UV - vec2(0.0, pixel.y));

    cor /= 8.0;

    vec3 cor_nevoa = vec3(0.08, 0.10, 0.16);

    cor.rgb = mix(cor.rgb, cor_nevoa, nevoa);

    COLOR = cor;
}