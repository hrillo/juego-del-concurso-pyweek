extends Node2D

func _on_entradacaminoarriba_body_entered(body: Node2D) -> void:
	if body.name.begins_with("personaje 2D") or body.is_in_group("jugador"):
		get_tree().call_deferred("change_scene_to_file", "res://scenes/zonapuzzle.tscn")
