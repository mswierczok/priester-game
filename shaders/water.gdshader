shader_type spatial;
render_mode cull_disabled;
uniform sampler2D reflection : source_color, filter_linear, repeat_disable;
uniform bool mirror = false;
uniform sampler2D screen : hint_screen_texture, filter_linear;
varying vec3 pos;
void vertex() {
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec2 waves = vec2(sin(pos.x*3.+pos.z*2.+TIME*2.7)+cos(pos.z*6.-TIME),sin(pos.z*4.+TIME*1.6)+cos(pos.x*5.-TIME))*.005;
	vec3 sky=vec3(.39,.59,.63);
	if(mirror) sky=texture(reflection,clamp(vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+waves,vec2(.002),vec2(.998))).rgb;
	float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	vec3 bed=texture(screen,clamp(SCREEN_UV+waves,vec2(.002),vec2(.998))).rgb;
	ALBEDO=vec3(.006,.046,.054);
	EMISSION=mix(bed*vec3(.16,.33,.32),sky*vec3(.35,.52,.56),.25+edge*.7);
	ROUGHNESS=.22;
}
