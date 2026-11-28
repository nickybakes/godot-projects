shader_type spatial;
render_mode diffuse_toon;
#include "SI_Util_01.gdshaderinc"

uniform sampler2D mainTexture : filter_linear_mipmap;
uniform float emissive = 1.0;
uniform vec2 textureScale = vec2(1, 1);
uniform vec2 textureScroll = vec2(0, 0);
uniform float textureRotation = 0;
uniform vec3 color : source_color = vec3(1, 1, 1);

uniform float roughness : hint_range(0.0, 2.0, 0.01) = .3;
uniform float metallic : hint_range(0.0, 2.0, 0.01) = .3;
uniform float fresnelPower = 1.0;
uniform float fresnelMultiply = 1.0;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 uvs = (UV * textureScale) + (TIME * textureScroll);
	uvs += vec2(.5);
	float si = sin(textureRotation);
	float co = sin(textureRotation);
	uvs.x = (uvs.x * co) - (uvs.y + si);
	uvs.y = (uvs.x * si) + (uvs.y + co);
	uvs -= vec2(.5);
	vec4 sample = texture(mainTexture, uvs);
	
	float fresnel = dot(NORMAL, VIEW);
	
	fresnel = pow(fresnel, fresnelPower);
	fresnel = fresnel * fresnelMultiply;
	fresnel = saturate(1.0 - fresnel);
	
	ALBEDO = (sample.rgb * color + fresnel) * emissive;
	ROUGHNESS = roughness;
	METALLIC = metallic;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
