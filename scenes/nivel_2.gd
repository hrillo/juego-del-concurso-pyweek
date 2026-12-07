extends Node2D

@onready var jugador: CharacterBody2D = get_node_or_null("personaje 2D pricipal")
var pepitas_recogidas: int = 0
var total_pepitas: int = 3
var juego_terminado: bool = false

var etiqueta_estado: Label
var portal_salida: Area2D
var luz_portal: PointLight2D

func _ready() -> void:
	if jugador == null:
		for hijo in get_children():
			if hijo is CharacterBody2D:
				jugador = hijo
				break

	if jugador != null:
		jugador.position = Vector2(220, 340)
		_agregar_antorcha_jugador()

	_construir_escenario()
	_crear_ui()


func _agregar_antorcha_jugador() -> void:
	var luz := PointLight2D.new()
	luz.color = Color(1.0, 0.88, 0.65)
	luz.energy = 1.2
	luz.texture_scale = 2.4
	luz.texture = _crear_textura_luz()
	jugador.add_child(luz)


func _crear_textura_luz() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 256
	tex.height = 256
	return tex


func _construir_escenario() -> void:
	# Iluminación ambiental suave para resaltar tu fondo y las luces
	var oscuridad := CanvasModulate.new()
	oscuridad.color = Color(0.68, 0.65, 0.78)
	add_child(oscuridad)

	# Límites invisibles alrededor de la sala de la imagen
	_crear_limite(Vector2(576, 130), Vector2(1050, 30))
	_crear_limite(Vector2(576, 560), Vector2(1050, 30))
	_crear_limite(Vector2(130, 345), Vector2(30, 450))
	_crear_limite(Vector2(1020, 345), Vector2(30, 450))

	# 3 Pepitas de oro brillantes repartidas en la sala
	_crear_pepita(Vector2(370, 220))
	_crear_pepita(Vector2(580, 460))
	_crear_pepita(Vector2(780, 230))

	# Trampas de fuego del Supay
	_crear_trampa(Vector2(380, 350), Vector2(46, 110))
	_crear_trampa(Vector2(580, 290), Vector2(46, 120))
	_crear_trampa(Vector2(760, 400), Vector2(110, 46))

	# Portal verde de salida (a la derecha)
	portal_salida = Area2D.new()
	portal_salida.position = Vector2(930, 340)
	add_child(portal_salida)

	var col_portal := CollisionShape2D.new()
	var forma_portal := RectangleShape2D.new()
	forma_portal.size = Vector2(50, 100)
	col_portal.shape = forma_portal
	portal_salida.add_child(col_portal)

	var marco := ColorRect.new()
	marco.color = Color(0.1, 0.9, 0.5, 0.45)
	marco.size = Vector2(50, 100)
	marco.position = Vector2(-25, -50)
	portal_salida.add_child(marco)

	var particulas_portal := CPUParticles2D.new()
	particulas_portal.amount = 24
	particulas_portal.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particulas_portal.emission_rect_extents = Vector2(20, 45)
	particulas_portal.gravity = Vector2(0, -25)
	particulas_portal.scale_amount_min = 3.0
	particulas_portal.scale_amount_max = 6.0
	particulas_portal.color = Color(0.3, 1.0, 0.6)
	portal_salida.add_child(particulas_portal)

	luz_portal = PointLight2D.new()
	luz_portal.color = Color(0.2, 1.0, 0.5)
	luz_portal.energy = 0.6
	luz_portal.texture = _crear_textura_luz()
	portal_salida.add_child(luz_portal)

	portal_salida.body_entered.connect(_al_tocar_salida)


func _crear_limite(pos: Vector2, tam: Vector2) -> void:
	var muro := StaticBody2D.new()
	muro.position = pos
	add_child(muro)

	var col := CollisionShape2D.new()
	var forma := RectangleShape2D.new()
	forma.size = tam
	col.shape = forma
	muro.add_child(col)


func _crear_pepita(pos: Vector2) -> void:
	var area := Area2D.new()
	area.position = pos
	add_child(area)

	var col := CollisionShape2D.new()
	var forma := CircleShape2D.new()
	forma.radius = 18.0
	col.shape = forma
	area.add_child(col)

	var gema := Polygon2D.new()
	gema.polygon = PackedVector2Array([
		Vector2(0, -16), Vector2(14, -4), Vector2(10, 14),
		Vector2(-10, 14), Vector2(-14, -4)
	])
	gema.color = Color(1.0, 0.85, 0.1)
	area.add_child(gema)

	var luz := PointLight2D.new()
	luz.color = Color(1.0, 0.85, 0.2)
	luz.energy = 1.2
	luz.texture_scale = 0.9
	luz.texture = _crear_textura_luz()
	area.add_child(luz)

	var chispas := CPUParticles2D.new()
	chispas.amount = 12
	chispas.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	chispas.emission_sphere_radius = 14.0
	chispas.gravity = Vector2(0, -15)
	chispas.scale_amount_min = 2.0
	chispas.scale_amount_max = 4.0
	chispas.color = Color(1.0, 0.95, 0.4)
	area.add_child(chispas)

	area.body_entered.connect(func(body: Node2D):
		if body == jugador:
			pepitas_recogidas += 1
			area.queue_free()
			_actualizar_texto()
	)


func _crear_trampa(pos: Vector2, tam: Vector2) -> void:
	var area := Area2D.new()
	area.position = pos
	add_child(area)

	var col := CollisionShape2D.new()
	var forma := RectangleShape2D.new()
	forma.size = tam
	col.shape = forma
	area.add_child(col)

	var base := ColorRect.new()
	base.color = Color(0.75, 0.1, 0.05)
	base.size = tam
	base.position = -tam / 2.0
	area.add_child(base)

	var centro_lava := ColorRect.new()
	centro_lava.color = Color(1.0, 0.45, 0.05)
	centro_lava.size = tam - Vector2(12, 12)
	centro_lava.position = -(tam - Vector2(12, 12)) / 2.0
	area.add_child(centro_lava)

	var fuego := CPUParticles2D.new()
	fuego.amount = 18
	fuego.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fuego.emission_rect_extents = tam / 2.2
	fuego.gravity = Vector2(0, -35)
	fuego.scale_amount_min = 3.0
	fuego.scale_amount_max = 6.0
	fuego.color = Color(1.0, 0.55, 0.1)
	area.add_child(fuego)

	var luz := PointLight2D.new()
	luz.color = Color(1.0, 0.35, 0.1)
	luz.energy = 1.1
	luz.texture_scale = 1.2
	luz.texture = _crear_textura_luz()
	area.add_child(luz)

	area.body_entered.connect(func(body: Node2D):
		if body == jugador and not juego_terminado:
			jugador.position = Vector2(220, 340)
			etiqueta_estado.text = "¡El fuego del Supay te devolvió al inicio! Pepitas: %d/%d" % [pepitas_recogidas, total_pepitas]
	)


func _crear_ui() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)

	var panel := PanelContainer.new()
	panel.position = Vector2(24, 16)
	capa.add_child(panel)

	var margen := MarginContainer.new()
	margen.add_theme_constant_override("margin_left", 16)
	margen.add_theme_constant_override("margin_right", 16)
	margen.add_theme_constant_override("margin_top", 8)
	margen.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margen)

	etiqueta_estado = Label.new()
	margen.add_child(etiqueta_estado)
	_actualizar_texto()


func _actualizar_texto() -> void:
	if pepitas_recogidas < total_pepitas:
		etiqueta_estado.text = "Nivel 2: Recoge las 3 pepitas de oro sin tocar la lava (%d/%d)" % [pepitas_recogidas, total_pepitas]
	else:
		luz_portal.energy = 2.0
		etiqueta_estado.text = "¡Oro completo! Cruza el portal verde de la derecha para escapar."


func _al_tocar_salida(body: Node2D) -> void:
	if body == jugador and not juego_terminado:
		if pepitas_recogidas >= total_pepitas:
			juego_terminado = true
			jugador.set_physics_process(false)
			etiqueta_estado.text = "¡FELICIDADES! Has superado la prueba del Supay y escapado con el tesoro."
		else:
			etiqueta_estado.text = "Aún te faltan pepitas de oro (%d/%d) antes de salir." % [pepitas_recogidas, total_pepitas]
