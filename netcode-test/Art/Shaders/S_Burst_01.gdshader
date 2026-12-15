shader_type spatial;
render_mode unshaded;
#include "SI_Util_01.gdshaderinc"

uniform vec3 baseColor : source_color = vec3(1, 1, 1);
uniform vec3 fresnelColor : source_color = vec3(1, 1, 1);
uniform vec3 gradientColor : source_color = vec3(1, 1, 1);

uniform float emissive = 1.0;

uniform float fresnelPower = 1.0;
uniform float fresnelMultiply = 1.0;

uniform float fresnelTransitionPower = 1.0;
uniform float fresnelTransitionOffset = 0;
uniform float gradientTransitionPower = 1.0;
uniform float gradientTransitionOffset = 0;



void fragment() {
	float ft = 1.0 - saturate(pow(fresnelTransitionOffset + UV.y, fresnelTransitionPower));
	float gt = 1.0 - saturate(pow(gradientTransitionOffset + UV.y, gradientTransitionPower));
	
	float fresnel = dot(NORMAL, VIEW);
	fresnel = pow(fresnel, fresnelPower);
	fresnel = fresnel * fresnelMultiply;
	fresnel = saturate(fresnel);
	
	vec3 finalColor = mix(baseColor, gradientColor, gt);
	finalColor = mix(finalColor, fresnelColor, saturate(ft - fresnel));
	
	ALBEDO = finalColor * emissive;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
