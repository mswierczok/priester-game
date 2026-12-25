shader_type sky;

float hash(vec2 p) {
	return fract(sin(dot(mod(p, 500.0), vec2(41.3, 289.1))) * 41745.3);
}
float noise(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void sky() {
	vec3 d=EYEDIR;
	vec3 sun=normalize(vec3(.48,.33,-.81));
	float facing=max(dot(d,sun),0.);
	vec3 col=mix(vec3(1.18,.88,.57),vec3(.11,.34,.56),smoothstep(.0,.68,d.y));
	vec2 p=d.xz*2.7/max(.06,d.y+.06);
	float cloud=noise(p)*.52+noise(p*2.3)*.28+noise(p*5.)*.14+noise(p*12.)*.06;
	col=mix(col,vec3(1.44,1.19,.94),smoothstep(.47,.73,cloud)*smoothstep(.0,.26,d.y)*.86);
	COLOR=col+vec3(1.,.72,.38)*(pow(facing,14.)*.78+pow(facing,280.)*1.6+smoothstep(.9994,.99955,facing)*7.);
}
