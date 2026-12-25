shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
varying vec3 p;
void vertex() {
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	VERTEX.y+=sin(p.x*3.+TIME*2.+p.z)*.22;
}
void fragment() {
	float a=sin(p.x*2.+sin(p.z*4.-TIME)+TIME*1.6)+sin(p.z*2.+TIME);
	ALBEDO=mix(vec3(.008,.003,.022),vec3(.113,.044,.23),smoothstep(.85,2.,a));
	ALPHA=clamp(.66+.19*a-.14*p.y,.08,.92);
}
