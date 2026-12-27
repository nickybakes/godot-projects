vec4 triplanar_texture(vec3 worldPos, vec3 worldNormal, float textureScale, float blendFactor, sampler2D text){
	vec3 absNormal = abs(worldNormal);
	vec3 blendWeights = absNormal;
	blendWeights = pow(absNormal, vec3(blendFactor));
	blendWeights = normalize(blendWeights);
	
	vec4 a = texture(text, worldPos.zy * vec2(-sign(worldNormal.x), -1) * textureScale).rgba;
	vec4 b = texture(text, worldPos.xz * textureScale).rgba;
	vec4 c = texture(text, worldPos.xy * vec2(sign(worldNormal.z), -1) * textureScale).rgba;
	vec4 sampledColor = mix(a, b, blendWeights.y);
	sampledColor = mix(sampledColor, c, blendWeights.z);
	
	return sampledColor;
}

float triplanar_value(vec3 worldPos, vec3 worldNormal, float textureScale, float blendFactor, sampler2D text){
		vec3 absNormal = abs(worldNormal);
	vec3 blendWeights = absNormal;
	blendWeights = pow(absNormal, vec3(blendFactor));
	blendWeights = normalize(blendWeights);
	
	float a = texture(text, worldPos.yz * vec2(1, -1) * textureScale).r;
	float b = texture(text, worldPos.xz * textureScale).r;
	float c = texture(text, worldPos.xy * vec2(1, -1) * textureScale).r;
	float sampledValue = mix(a, b, blendWeights.y);
	sampledValue = mix(sampledValue, c, blendWeights.z);
	
	return sampledValue;
}