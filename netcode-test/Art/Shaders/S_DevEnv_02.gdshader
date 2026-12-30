shader_type spatial;

#include "SI_Util_01.gdshaderinc"
#include "SI_Triplanar_01.gdshaderinc"

global uniform float ringRadius;
global uniform vec2 ringPosition;

uniform sampler2D devTexture : source_color, filter_nearest;

uniform float textureScale = 1.5;
uniform float blendFactor = 50.0;
uniform float roughness : hint_range(0.0, 1.0, .01) = .75;
uniform float roughnessAdjust : hint_range(0.0, 1.0, .01) = .75;
uniform float metallic : hint_range(0.0, 1.0, .01) = .25;

uniform vec3 color : source_color = vec3(1, 1, 1);

group_uniforms ring;
uniform float ringRadiusMultiply = .95;
uniform float ringThreshold : hint_range(0.0, 1.0, .01) = .4;
uniform float outsideRingBrightness : hint_range(0.0, 1.0, .01) = .5;

void fragment() {
	vec3 WORLD_POS = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 WORLD_NORMAL = (INV_VIEW_MATRIX * vec4(normalize(NORMAL), 0.0)).xyz;
	
	float sampledValue = triplanar_texture(WORLD_POS, WORLD_NORMAL, textureScale, blendFactor, devTexture).r;
	
	vec3 sampledColor = color * sampledValue;
	
	float outsideRing = saturate(map(dist_sqrd(WORLD_POS.xz, ringPosition) - (ringRadius * ringRadius * ringRadiusMultiply), 0.0, ringThreshold, 0.0, 1.0));
	
	ALBEDO = mix(sampledColor, sampledColor * outsideRingBrightness, outsideRing);
	ROUGHNESS = roughness * clamp(sampledValue + roughnessAdjust, 0, 1);
	METALLIC = metallic;
}