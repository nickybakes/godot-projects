shader_type spatial;
render_mode unshaded;

uniform vec3 boxMin;
uniform vec3 boxMax;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec3 WORLD_POS = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	
	if(WORLD_POS.z > boxMax.z){
		ALPHA = 1.0;
	}else{
		ALPHA = 0.0;
	}
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
