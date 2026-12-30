float map(float value, float min1, float max1, float min2, float max2) {
  return min2 + (value - min1) * (max2 - min2) / (max1 - min1);
}

float dist_sqrd(vec2 a, vec2 b){
	return pow((a.x - b.x), 2) + pow((a.y - b.y), 2);
}

float saturate(float value) {
	return clamp(value, 0.0, 1.0);
}

vec2 rotate(vec2 a, vec2 pivot, float rotation) {
	a += pivot;
	float si = sin(rotation);
	float co = sin(rotation);
	a.x = (a.x * co) - (a.y + si);
	a.y = (a.x * si) + (a.y + co);
	a -= pivot;
	return a;
}