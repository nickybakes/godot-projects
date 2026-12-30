shader_type spatial;

#include "SI_Util_01.gdshaderinc"

global uniform float ringRadius;
global uniform vec2 ringPosition;

uniform sampler2D devTexture : source_color, filter_nearest;

uniform float textureScale = 1.5;
uniform float roughness : hint_range(0.0, 1.0, .01) = .75;
uniform float roughnessAdjust : hint_range(0.0, 1.0, .01) = .75;
uniform float metallic : hint_range(0.0, 1.0, .01) = .25;

uniform float brightness : hint_range(0.0, 1.0, .01) = 1.0;
uniform float saturation : hint_range(0.0, 1.0, .01) = 1.0;

group_uniforms ring;
uniform float ringRadiusMultiply = .95;
uniform float ringThreshold : hint_range(0.0, 1.0, .01) = .4;
uniform float outsideRingBrightness : hint_range(0.0, 1.0, .01) = .5;

void vertex() {
	COLOR.r = map(cos(NODE_POSITION_WORLD.x * 5.0), 0.0, 1.0, .4, .8);
	COLOR.g = map(sin(NODE_POSITION_WORLD.y * 5.0), 0.0, 1.0, .5, .8);
	COLOR.b = map(sin(NODE_POSITION_WORLD.z * 5.0), 0.0, 1.0, .4, .8);
}

void fragment() {
	vec3 WORLD_POS = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 WORLD_NORMAL = (INV_VIEW_MATRIX * vec4(normalize(NORMAL), 0.0)).xyz;
	vec3 absNormal = abs(WORLD_NORMAL);
	vec3 blendWeights = absNormal;
	blendWeights = pow(absNormal, vec3(50.0));
	blendWeights = normalize(blendWeights);
	
	float a = texture(devTexture, WORLD_POS.yz * vec2(1, -1) * textureScale).r;
	float b = texture(devTexture, WORLD_POS.xz * textureScale).r;
	float c = texture(devTexture, WORLD_POS.xy * vec2(1, -1) * textureScale).r;
	float sampledValue = mix(a, b, blendWeights.y);
	sampledValue = mix(sampledValue, c, blendWeights.z);
	
	vec3 adjustedColor = mix(COLOR.rgb, vec3(sampledValue), 1.0 - saturation) * brightness;
	
	vec3 sampledColor = adjustedColor * sampledValue;
	
	float outsideRing = saturate(map(dist_sqrd(WORLD_POS.xz, ringPosition) - (ringRadius * ringRadius * ringRadiusMultiply), 0.0, ringThreshold, 0.0, 1.0));
	
	ALBEDO = mix(sampledColor, sampledColor * outsideRingBrightness, outsideRing);
	ROUGHNESS = roughness * clamp(sampledValue + roughnessAdjust, 0, 1);
	METALLIC = metallic;
}