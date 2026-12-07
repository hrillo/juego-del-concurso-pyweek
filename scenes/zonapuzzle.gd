extends Node2D

@export var jugador_path: NodePath
@onready var jugador: Node = get_node_or_null(jugador_path)
@onready var trigger: Area2D = get_node_or_null("Puzzeltriger")

var puzzle_activo: bool = false
var puzzle_completado: bool = false
var indice_pregunta: int = 0

var capa_ui: CanvasLayer
var panel_dialogo: PanelContainer
var etiqueta_titulo: Label
var contenedor_botones: VBoxContainer
var boton_reintentar: Button

var preguntas: Array[Dictionary] = [
	{
		"pregunta": "El Supay: \"Entras a mis dominios buscando riqueza. ¿Qué trae realmente tu corazón a esta mina?\"",
		"opciones": ["Ambición sin límites", "Sustento honesto para mi familia", "Curiosidad por robar tu oro"],
		"correcta": 1
	},
	{
		"pregunta": "El Supay: \"Si encuentras una veta de oro mientras tu compañero cae herido, ¿qué haces?\"",
		"opciones": ["Aseguro el oro primero", "Dejo todo y lo ayudo a salir", "Me escondo para no compartir"],
		"correcta": 1
	},
	{
		"pregunta": "El Supay: \"La montaña exige respeto antes de entregar sus frutos. ¿Cómo honras la tierra?\"",
		"opciones": ["Agradeciendo y tomando solo lo justo", "Destruyendo la roca sin mirar atrás", "Ignorando las señales de peligro"],
		"correcta": 0
	},
	{
		"pregunta": "El Supay: \"Muchos mienten en la oscuridad creyendo que nadie los ve. ¿Cuál es tu mayor virtud?\"",
		"opciones": ["La astucia para engañar", "La palabra limpia y la verdad", "La fuerza sobre los demás"],
		"correcta": 1
	},
	{
		"pregunta": "El Supay: \"Última prueba, minero. Si te concedo el paso, ¿qué harás al salir de la mina?\"",
		"opciones": ["Volveré a saquear todo", "Compartiré con los míos y no abusaré", "Me olvidaré de esta promesa"],
		"correcta": 1
	}
]


func _ready() -> void:
	if jugador == null:
		jugador = get_node_or_null("personaje 2D pricipal")
	_crear_interfaz()

	# Conecta automáticamente el trigger si no estaba conectado en el editor
	if trigger != null and not trigger.body_entered.is_connected(_on_puzzletriger_body_entered):
		trigger.body_entered.connect(_on_puzzletriger_body_entered)


func _crear_interfaz() -> void:
	capa_ui = CanvasLayer.new()
	capa_ui.layer = 10
	add_child(capa_ui)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa_ui.add_child(centro)

	panel_dialogo = PanelContainer.new()
	panel_dialogo.visible = false
	panel_dialogo.custom_minimum_size = Vector2(600, 240)
	centro.add_child(panel_dialogo)

	var margen := MarginContainer.new()
	margen.add_theme_constant_override("margin_left", 20)
	margen.add_theme_constant_override("margin_right", 20)
	margen.add_theme_constant_override("margin_top", 20)
	margen.add_theme_constant_override("margin_bottom", 20)
	panel_dialogo.add_child(margen)

	var caja_vertical := VBoxContainer.new()
	caja_vertical.add_theme_constant_override("separation", 14)
	margen.add_child(caja_vertical)

	etiqueta_titulo = Label.new()
	etiqueta_titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caja_vertical.add_child(etiqueta_titulo)

	contenedor_botones = VBoxContainer.new()
	contenedor_botones.add_theme_constant_override("separation", 8)
	caja_vertical.add_child(contenedor_botones)

	boton_reintentar = Button.new()
	boton_reintentar.text = "Reintentar prueba"
	boton_reintentar.visible = false
	boton_reintentar.pressed.connect(_al_pulsar_reintentar)
	caja_vertical.add_child(boton_reintentar)


func _bloquear_movimiento_jugador(bloquear: bool) -> void:
	if jugador == null:
		return
	jugador.set_physics_process(!bloquear)
	jugador.set_process(!bloquear)
	if bloquear and jugador is CharacterBody2D:
		jugador.velocity = Vector2.ZERO


func _mostrar_pregunta_actual() -> void:
	panel_dialogo.visible = true
	boton_reintentar.visible = false
	contenedor_botones.visible = true

	for hijo in contenedor_botones.get_children():
		hijo.queue_free()

	var actual: Dictionary = preguntas[indice_pregunta]
	etiqueta_titulo.text = "(%d/5) %s" % [indice_pregunta + 1, actual["pregunta"]]

	var opciones: Array = actual["opciones"]
	for i in range(opciones.size()):
		var btn := Button.new()
		btn.text = opciones[i]
		btn.pressed.connect(_al_elegir_opcion.bind(i))
		contenedor_botones.add_child(btn)


func _al_elegir_opcion(indice_elegido: int) -> void:
	var correcta: int = preguntas[indice_pregunta]["correcta"]
	if indice_elegido == correcta:
		indice_pregunta += 1
		if indice_pregunta < preguntas.size():
			_mostrar_pregunta_actual()
		else:
			_completar_puzzle()
	else:
		contenedor_botones.visible = false
		etiqueta_titulo.text = "El Supay: \"Has mentido. Inténtalo de nuevo, solo la honestidad te abrirá el paso.\""
		boton_reintentar.visible = true


func _al_pulsar_reintentar() -> void:
	indice_pregunta = 0
	_mostrar_pregunta_actual()


func _completar_puzzle() -> void:
	puzzle_completado = true
	puzzle_activo = false
	contenedor_botones.visible = false
	etiqueta_titulo.text = "El Supay: \"Tu corazón es limpio. Puedes pasar, minero.\""
	await get_tree().create_timer(2.0).timeout
	panel_dialogo.visible = false
	_bloquear_movimiento_jugador(false)


func _on_puzzletriger_body_entered(body: Node2D) -> void:
	if puzzle_completado or puzzle_activo:
		return
	if body == jugador or body.name == "personaje 2D pricipal" or body.is_in_group("jugador"):
		puzzle_activo = true
		_bloquear_movimiento_jugador(true)
		_mostrar_pregunta_actual()
