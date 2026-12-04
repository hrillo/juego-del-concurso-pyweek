extends Node2D

@export var jugador_path: NodePath
@onready var jugador: Node = get_node_or_null(jugador_path)

# Ajusta estas rutas si en tu escena zonapuzzle.tscn tienen otro nombre o jerarquía:
@onready var contenedor_botones: Control = get_node_or_null("UI/contenedor_botones")
@onready var etiqueta_titulo: Label = get_node_or_null("UI/etiqueta_titulo")
@onready var boton_reintentar: BaseButton = get_node_or_null("UI/boton_reintentar")

var puzzle_activo: bool = false
var puzzle_completado: bool = false
var posicion_entrada: Vector2 = Vector2.ZERO


func _ready() -> void:
	if jugador == null:
		jugador = get_node_or_null("personaje 2D pricipal")
	if boton_reintentar != null:
		boton_reintentar.visible = false
	if contenedor_botones != null:
		contenedor_botones.visible = false


func _bloquear_movimiento_jugador(bloquear: bool) -> void:
	if jugador == null:
		return
	jugador.set_physics_process(!bloquear)
	jugador.set_process(!bloquear)
	if bloquear and jugador is CharacterBody2D:
		jugador.velocity = Vector2.ZERO


func _mostrar_pregunta_actual() -> void:
	if contenedor_botones != null:
		contenedor_botones.visible = true
	if etiqueta_titulo != null:
		etiqueta_titulo.text = "El Supay: \"Inténtalo de nuevo. Solo la honestidad te abrirá el paso.\""
	# Aquí coloca la lógica que carga el texto y opciones de la pregunta actual


func _on_puzzletriger_body_entered(body: Node2D)->void:
	if puzzle_completado or puzzle_activo:
		return
	if body == jugador or body.name == "personaje 2D pricipal" or body.is_in_group("jugador"):
		puzzle_activo = true
		if jugador != null and "global_position" in jugador:
			posicion_entrada = jugador.global_position
		_bloquear_movimiento_jugador(true)
		_mostrar_pregunta_actual()
