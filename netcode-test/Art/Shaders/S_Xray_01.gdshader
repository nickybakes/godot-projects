shader_type spatial;
render_mode unshaded, depth_test_inverted;
#include "SI_Tone_01.gdshaderinc"
#include "SI_Util_01.gdshaderinc"

uniform vec3 color : source_color = vec3(1, 1, 1);
uniform float brightness : hint_range(0.0, 1.0, 0.01) = .25;
uniform float fresnelPower = 1.0;
uniform float fresnelMultiply = 1.0;

group_uniforms textureDisplay;
uniform sampler2D mainTexture : filter_linear_mipmap;
uniform float emissive = 1.0;
uniform vec2 textureScale = vec2(1, 1);
uniform vec2 textureScroll = vec2(0, 0);
uniform float textureRotation = 0;

void fragment() {
	float value = pow(dot(NORMAL, VIEW), fresnelPower) * fresnelMultiply;
	vec2 tone = tone(VERTEX);
	ALPHA = .5 * (clamp(trunc(value + tone.y), 0.0, 1.0)) * 2.0;
	
	vec2 uvs = (UV * textureScale) + (TIME * textureScroll);
	uvs = rotate(uvs, vec2(.5), textureRotation);
	vec4 sample = texture(mainTexture, uvs);
	
	ALBEDO = (sample.rgb * color * brightness) * emissive;
}
