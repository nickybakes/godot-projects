shader_type spatial;
render_mode unshaded;
#include "SI_Util_01.gdshaderinc"

uniform vec3 color : source_color = vec3(1, 1, 1);
uniform float emissive = 1.0;
uniform float alpha : hint_range(0.0, 1.0, .01) = 1.0;

uniform float gradientPower = 1.0;
uniform float gradientMultiply = 1.0;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	ALBEDO = color * emissive;
	ALPHA = saturate(pow(UV.y, gradientPower) * gradientMultiply) * alpha;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
