extends Node2D

@onready var caja_mensaje: Control = $UI/cajamensaje
@onready var texto_mensaje: Label = $UI/cajamensaje/textomensaje

func _ready() -> void:
	if caja_mensaje != null:
		caja_mensaje.visible = false

func mostrar_mensaje(mensaje: String) -> void:
	if caja_mensaje != null and texto_mensaje != null:
		texto_mensaje.text = mensaje
		caja_mensaje.visible = true

func ocultar_mensaje() -> void:
	if caja_mensaje != null:
		caja_mensaje.visible = false
