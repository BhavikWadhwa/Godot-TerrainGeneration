extends Camera3D

@export var move_speed : float = 15.0
@export var look_sensitivity : float = 0.2
var mouse_captured := true

func _ready():
	current = true  # make this the active camera
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _process(delta):
	var dir = Vector3.ZERO

	if Input.is_action_pressed("move_forward"):
		dir -= transform.basis.z
	if Input.is_action_pressed("move_backward"):
		dir += transform.basis.z
	if Input.is_action_pressed("move_left"):
		dir -= transform.basis.x
	if Input.is_action_pressed("move_right"):
		dir += transform.basis.x
	if Input.is_action_pressed("move_up"):
		dir += transform.basis.y
	if Input.is_action_pressed("move_down"):
		dir -= transform.basis.y

	if dir != Vector3.ZERO:
		translate(dir.normalized() * move_speed * delta)

func _input(event):
	if event is InputEventMouseMotion and mouse_captured:
		rotate_y(deg_to_rad(-event.relative.x * look_sensitivity))
		rotate_x(deg_to_rad(-event.relative.y * look_sensitivity))
		rotation_degrees.x = clamp(rotation_degrees.x, -89, 89)

	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		mouse_captured = false
