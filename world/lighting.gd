extends WorldEnvironment

var sun := DirectionalLight3D.new()

func _ready():
	var e := Environment.new()
	environment = e
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	var sky := ShaderMaterial.new()
	sky.shader = preload("res://shaders/sky.gdshader")
	e.sky.sky_material = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("acbfe2")
	e.ambient_light_energy = 0.64
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.fog_enabled = true
	e.fog_light_color = Color("e6c6a2")
	e.fog_density = 0.004
	e.fog_sky_affect = 0.13
	e.volumetric_fog_density = 0.0045
	e.volumetric_fog_length = 78
	e.volumetric_fog_ambient_inject = 0.32
	e.volumetric_fog_sky_affect = 0.16
	e.ssao_radius = 1.4
	e.ssao_intensity = 2.4
	e.glow_intensity = 0.68
	e.glow_bloom = 0.06
	add_child(sun)
	sun.rotation_degrees = Vector3(-28, 148, 0)
	sun.light_color = Color("ffdb9f")
	sun.light_energy = 1.65
	sun.light_angular_distance = 1.2
	sun.directional_shadow_max_distance = 82
	quality(true)

func quality(high):
	var forward = RenderingServer.get_current_rendering_method() == "forward_plus"
	environment.volumetric_fog_enabled = high and forward
	environment.ssao_enabled = high and forward
	environment.glow_enabled = high
	environment.sdfgi_enabled = false
	sun.shadow_enabled = high
	RenderingServer.sub_surface_scattering_set_quality(RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_MEDIUM if high else RenderingServer.SUB_SURFACE_SCATTERING_QUALITY_DISABLED)
