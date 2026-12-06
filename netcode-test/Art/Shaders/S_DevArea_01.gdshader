shader_type spatial;
render_mode unshaded;

#include "SI_Util_01.gdshaderinc"

uniform sampler2D mainTexture : source_color, filter_nearest;

uniform vec3 color : source_color = vec3(1, 1, 1);
uniform float textureScale = 1.5;
uniform float alpha : hint_range(0.0, 1.0, .01) = 1.0;

uniform vec3 bgColor : source_color = vec3(1, 1, 1);
uniform float bgAlpha : hint_range(0.0, 1.0, .01) = 0.1;


void fragment() {
	vec3 WORLD_POS = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 WORLD_NORMAL = (INV_VIEW_MATRIX * vec4(normalize(NORMAL), 0.0)).xyz;
	vec3 absNormal = abs(WORLD_NORMAL);
	vec3 blendWeights = pow(absNormal, vec3(100.0));
	blendWeights = normalize(blendWeights);
	vec2 WORLD_UV = (blendWeights.x * WORLD_POS.zy * vec2(1, -1)) + (blendWeights.y * WORLD_POS.xz) + (blendWeights.z * WORLD_POS.xy * vec2(1, -1));
	
	vec4 sample = texture(mainTexture, WORLD_UV * textureScale);
	
	
	ALBEDO = mix(bgColor, sample.rgb * color, sample.a);
	ALPHA = mix(bgAlpha, alpha, sample.a);
}
