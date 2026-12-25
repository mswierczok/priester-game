extends Node3D

var arm := SpringArm3D.new()
var view := Camera3D.new()
var distance := 4.6
var sensitivity := 0.003

func _ready():
	position.y = 1.55
	add_child(arm)
	arm.rotation.x = -0.104
	arm.spring_length = distance
	arm.margin = 0.12
	arm.collision_mask = 1
	var probe := SphereShape3D.new()
	probe.radius = 0.21
	arm.shape = probe
	arm.add_child(view)
	view.fov = 65
	view.near = 0.06
	view.far = 650
	view.current = true

func _unhandled_input(event):
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		rotation.y -= event.relative.x * sensitivity
		arm.rotation.x = clampf(arm.rotation.x - event.relative.y * sensitivity, -1.2, 0.65)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			distance = maxf(distance - 0.5, 2.0)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			distance = minf(distance + 0.5, 8.0)

func _physics_process(dt):
	arm.spring_length = lerpf(arm.spring_length, distance, 1.0 - exp(-10 * dt))
