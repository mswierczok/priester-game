shader_type spatial;
varying vec2 p;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	vec2 v=p*2.6;
	float t=TIME*.75;
	for(int i=1;i<=3;i++){
		v+=sin(v.yx*1.4+t+float(i))*0.54;
	}
	float lines=pow(1.-abs(sin(v.x+sin(v.y+t))*.54+cos(v.y-t)*.46),9.);
	ALBEDO=vec3(.11,.18,.13);
	EMISSION=vec3(.21,.36,.25)*lines;
}
