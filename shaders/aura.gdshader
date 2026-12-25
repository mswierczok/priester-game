shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec3 tint : source_color;
void fragment() {
	float rim=pow(1.-abs(dot(NORMAL,VIEW)),2.3);
	float band=pow(max(0.,cos(VERTEX.y*9.+TIME*2.6)),9.);
	ALBEDO=tint*(1.4+rim*3.);
	ALPHA=.025+.38*rim+.042*band;
}
