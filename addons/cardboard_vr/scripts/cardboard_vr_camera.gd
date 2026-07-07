class_name CardboardVRCamera
extends Camera3D

@export var active: bool = true

@export_category("Controls")
@export var use_gyroscope: bool = true
@export var mouse_sensitivity: float = 0.003
@export var gyroscope_factor: float = 0.5
@export var rotate_parent: bool = true
@export var handle_mouse_capture: bool = true
@export var input_cancel: String = "cancel"

@export_category("Eyes")
@export_range(0.1, 2.0) var eyes_separation: float = 2.0
@export_range(0, 5.0) var eye_height: float = 0.8
@export_range(-360, 360) var eye_convergency_angle: float = 3.0

var view_scene = preload("res://addons/cardboard_vr/scenes/CardboardView.tscn")

# Volvemos a pivots individuales limpios para evitar errores de duplicación en Viewports
var left_eye_pivot: Node3D = Node3D.new()
var right_eye_pivot: Node3D = Node3D.new()

var left_camera_3d: Camera3D = Camera3D.new()
var right_camera_3d: Camera3D = Camera3D.new()
var left_eye_sub_viewport: SubViewport = SubViewport.new()
var right_eye_sub_viewport: SubViewport = SubViewport.new()

var view: CardboardView
var parent: CharacterBody3D

func _ready() -> void:
	parent = get_parent()
	
	# Construir jerarquía del ojo izquierdo
	left_eye_pivot.add_child(left_camera_3d)
	left_eye_sub_viewport.add_child(left_eye_pivot)
	
	# Construir jerarquía del ojo derecho
	right_eye_pivot.add_child(right_camera_3d)
	right_eye_sub_viewport.add_child(right_eye_pivot)
	
	# Añadir Viewports a la escena principal
	view = view_scene.instantiate()
	add_child(view)
	add_child(left_eye_sub_viewport)
	add_child(right_eye_sub_viewport)
	
	view.SetViewPorts(left_eye_sub_viewport, right_eye_sub_viewport)
	
	# Configurar offsets de distancia interpupilar (IPD) directamente en las cámaras
	left_camera_3d.position.x = -eyes_separation
	right_camera_3d.position.x = eyes_separation
	
	# Ángulo de convergencia (ligera rotación hacia el centro para el efecto 3D)
	left_camera_3d.rotate_y(deg_to_rad(eye_convergency_angle))
	right_camera_3d.rotate_y(deg_to_rad(-eye_convergency_angle))


func _input(event: InputEvent) -> void:
	if not active:
		return

	if handle_mouse_capture:
		if event is InputEventMouseButton:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif Input.is_action_just_pressed(input_cancel):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if not use_gyroscope and event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if rotate_parent and parent:
			parent.rotate_y(-event.relative.x * mouse_sensitivity)
			
		# Aplicamos la misma rotación limpia a ambos pivots usando una función helper interna
		_rotate_eye_pivots_y(-event.relative.x * mouse_sensitivity)
		_rotate_eye_pivots_x_local(-event.relative.y * mouse_sensitivity)
		_clamp_pivots_rotation()


func _process(_delta: float) -> void:
	if not active or not parent:
		return

	# Actualizamos la posición global de ambos ojos respecto al padre de forma idéntica
	var target_position = parent.global_position + Vector3(0, eye_height, 0)
	left_eye_pivot.global_position = target_position
	right_eye_pivot.global_position = target_position

	if use_gyroscope:
		var gyro = Input.get_gyroscope()
		
		# Aplicar rotaciones basadas en el giroscopio de forma simultánea
		left_eye_pivot.rotate_object_local(Vector3.RIGHT, gyro.x * gyroscope_factor)
		right_eye_pivot.rotate_object_local(Vector3.RIGHT, gyro.x * gyroscope_factor)
		
		left_eye_pivot.rotate_object_local(Vector3.UP, gyro.z * gyroscope_factor)
		right_eye_pivot.rotate_object_local(Vector3.UP, gyro.z * gyroscope_factor)
		
		_clamp_pivots_rotation()


# --- Funciones Helpers para mantener el código limpio y sin repetir líneas extensas ---

func _rotate_eye_pivots_y(amount: float) -> void:
	left_eye_pivot.rotate_y(amount)
	right_eye_pivot.rotate_y(amount)

func _rotate_eye_pivots_x_local(amount: float) -> void:
	left_eye_pivot.rotate_object_local(Vector3.RIGHT, amount)
	right_eye_pivot.rotate_object_local(Vector3.RIGHT, amount)

func _clamp_pivots_rotation() -> void:
	var limit = deg_to_rad(90)
	left_eye_pivot.rotation.x = clamp(left_eye_pivot.rotation.x, -limit, limit)
	right_eye_pivot.rotation.x = clamp(right_eye_pivot.rotation.x, -limit, limit)
