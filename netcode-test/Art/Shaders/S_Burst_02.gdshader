shader_type spatial;
render_mode unshaded;
#include "SI_Util_01.gdshaderinc"

uniform vec3 color : source_color = vec3(1, 1, 1);
uniform float fresnelColorMultiply = 1.5;
uniform float fresnelColorAdd = .25;

uniform float emissive = 1.0;

uniform float fresnelPower = 1.0;
uniform float fresnelMultiply = 1.0;

uniform float fresnelTransitionPower = 1.0;
uniform float fresnelTransitionOffset = 0;



void fragment() {
	float ft = 1.0 - saturate(pow(fresnelTransitionOffset + UV.y, fresnelTransitionPower));
	
	float fresnel = dot(NORMAL, VIEW);
	fresnel = pow(fresnel, fresnelPower);
	fresnel = fresnel * fresnelMultiply;
	fresnel = saturate(fresnel);
	
	vec3 finalColor = mix(color, (color + fresnelColorAdd) * fresnelColorMultiply, saturate(ft - fresnel));
	
	ALBEDO = finalColor * emissive;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
