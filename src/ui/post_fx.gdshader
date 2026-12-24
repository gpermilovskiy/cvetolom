shader_type canvas_item;
// ColorRect поверх 3D внутри SubViewport, anchors = Full Rect.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float color_steps : hint_range(4.0, 64.0, 1.0) = 16.0;
uniform float dither_amount : hint_range(0.0, 1.0) = 0.6;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.45;
uniform float grain_amount : hint_range(0.0, 0.3) = 0.05;

const mat4 BAYER = mat4(
	vec4(0.0, 8.0, 2.0, 10.0), vec4(12.0, 4.0, 14.0, 6.0),
	vec4(3.0, 11.0, 1.0, 9.0), vec4(15.0, 7.0, 13.0, 5.0)) / 16.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float b = BAYER[int(mod(FRAGCOORD.x, 4.0))][int(mod(FRAGCOORD.y, 4.0))];
	c = floor(c * color_steps + b * dither_amount) / color_steps;  // дизеринг
	c += (hash(FRAGCOORD.xy + vec2(TIME)) - 0.5) * grain_amount;   // зерно
	float d = distance(SCREEN_UV, vec2(0.5));
	c *= 1.0 - vignette_strength * smoothstep(0.35, 0.75, d);      // виньетка
	COLOR = vec4(c, 1.0);
}