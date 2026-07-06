extends Camera3D

# Sensibilidad para ajustar la velocidad de rotación
var sensibilidad: float = 1.0

func _ready() -> void:
	# En Godot 4 no hay un método "is_sen_ready". 
	# Si queremos saber si el giroscopio responde, podemos hacer una pequeña trampa
	# o simplemente confiar en el _process, ya que si no existe, devolverá Vector3.ZERO.
	pass

func _process(delta: float) -> void:
	# El método correcto en Godot 4 es Input.get_gyroscope()
	var gyro = Input.get_gyroscope()
	
	# Si el giroscopio está devolviendo datos (no es un vector vacío)
	if gyro != Vector3.ZERO:
		# Rotamos la cámara usando los valores del sensor
		rotate_x(+gyro.x * delta * sensibilidad)
		rotate_y(+gyro.y * delta * sensibilidad)
