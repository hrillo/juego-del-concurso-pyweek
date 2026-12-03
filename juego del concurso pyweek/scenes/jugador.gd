extends CharacterBody2D

@export var speed: float = 180.0
@export var tex_abajo: Texture2D
@export var tex_arriba: Texture2D
@export var tex_derecha: Texture2D
@export var tex_izquierda: Texture2D

@onready var sprite: Sprite2D = $Sprite2D

func _physics_process(_delta: float) -> void:
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * speed
	move_and_slide()

	if dir != Vector2.ZERO:
		actualizar_sprite(dir)

func actualizar_sprite(dir: Vector2) -> void:
	# Prioriza el eje con mayor desplazamiento para que no parpadee en diagonales
	if abs(dir.x) > abs(dir.y):
		if dir.x > 0.0 and tex_derecha != null:
			sprite.texture = tex_derecha
		elif dir.x < 0.0 and tex_izquierda != null:
			sprite.texture = tex_izquierda
	else:
		if dir.y > 0.0 and tex_abajo != null:
			sprite.texture = tex_abajo
		elif dir.y < 0.0 and tex_arriba != null:
			sprite.texture = tex_arriba
