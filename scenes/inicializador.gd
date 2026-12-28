extends Node

func _ready() -> void:
	if DisplayServer.is_touchscreen_available():
		get_tree().change_scene_to_file("res://scenes/TelaInicialMobile.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/tela_inicial.tscn")
