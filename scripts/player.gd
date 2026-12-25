extends CharacterBody3D

signal stepped
var rig := preload("camera.gd").new()
var model := Node3D.new()
var shape := CapsuleShape3D.new()
var hitbox := CollisionShape3D.new()
var ladders: Array[Vector3] = []
var climbing := false
var balancing := false
var stride := 0.0
var landing := 0.0
var speed_bonus := 0.0
var grace := 0.0
var buffered := 0.0
var limbs: Array[Node3D] = []
var crouch := false

func _ready():
	collision_layer = 2
	floor_snap_length = 0.35
	shape.height = 1.84
	shape.radius = 0.32
	hitbox.shape = shape
	hitbox.position.y = 0.92
	add_child(hitbox)
	add_child(rig)
	add_child(model)

func warp(to: Vector3):
	position = to
	velocity = Vector3.ZERO
	climbing = false
	grace = 0
	buffered = 0
	reset_physics_interpolation()

func _physics_process(dt):
	var axis := Input.get_vector("Links", "Rechts", "Vor", "Zurück")
	var dir := rig.basis * Vector3(axis.x, 0, axis.y)
	crouch = Input.is_action_pressed("Ducken")
	if not crouch and shape.height < 1.8:
		crouch = test_move(global_transform, Vector3.UP * 0.72)
	shape.height = 1.14 if crouch else 1.84
	hitbox.position.y = shape.height / 2
	rig.position.y = lerpf(rig.position.y, shape.height * 0.84, minf(dt * 14, 1))
	var speed := 4.6 + speed_bonus
	if crouch or balancing or Input.is_action_pressed("Gehen"):
		speed = 1.85
	elif Input.is_action_pressed("Sprint"):
		speed *= 1.65
	var v := Vector3(velocity.x, 0, velocity.z).move_toward(dir * speed, dt * 32)
	velocity.x = v.x
	velocity.z = v.z
	grace = 0.12 if is_on_floor() else grace - dt
	buffered = 0.14 if Input.is_action_just_pressed("Springen") else buffered - dt
	velocity.y -= dt * 22
	if buffered > 0 and grace > 0 and not crouch:
		velocity.y = 7.5
		grace = 0
		buffered = 0
	# Automatically step over low ledges when the capsule has room above.
	if is_on_floor() and dir.length() > 0 and not crouch and velocity.y <= 0:
		var motion := dir * 0.13
		var up := Vector3.UP * 0.49
		if test_move(global_transform, motion) and not test_move(global_transform, up) and not test_move(global_transform.translated(up), motion):
			position += up
	for top in ladders:
		if absf(position.x - top.x) < 0.84 and absf(position.z - top.z) < 0.85 and position.y < top.y and dir.z < -0.4:
			climbing = true
			velocity = Vector3(0, 3.2, 0)
			if position.y + velocity.y * dt >= top.y:
				warp(top + Vector3(0, 0.06, -1.2))
			break
		climbing = false
	var falling := velocity.y
	move_and_slide()
	if is_on_floor() and falling < -4:
		landing = 0.22
		stepped.emit()
	if dir.length() > 0.01:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-dir.x, -dir.z), 1 - exp(-16 * dt))
	animate(dt, v.length())

func animate(dt, speed):
	landing = move_toward(landing, 0, dt * 1.6)
	var prev := stride
	stride += speed * dt * 2.1
	if is_on_floor() and floori(stride / PI) != floori(prev / PI):
		stepped.emit()
	var swing := sin(stride) * minf(speed * 0.095, 0.64)
	if climbing:
		swing = sin(stride * 2) * 0.8
	elif not is_on_floor():
		swing = 0.35
	model.position.y = absf(swing) * 0.09
	model.scale.y = lerpf(model.scale.y, (0.6 if crouch else 1.0) - landing, minf(dt * 16, 1))
	model.rotation.x = lerpf(model.rotation.x, -0.019 * speed, minf(dt * 10, 1))
	for i in limbs.size():
		var side := 1 if i % 2 == 0 else -1
		var target: float = swing * side * (1 if i < 2 else -0.8)
		limbs[i].rotation.x = lerpf(limbs[i].rotation.x, target, minf(dt * 22, 1))
		if i >= 2:
			limbs[i].rotation.z = lerpf(limbs[i].rotation.z, side * (1.2 if balancing else 0.12), dt * 10)
