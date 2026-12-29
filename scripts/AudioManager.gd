extends Node

var audio_mutado: bool = false


func alternar_audio() -> void:
	audio_mutado = not audio_mutado

	var master_bus = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(master_bus, audio_mutado)


func esta_mutado() -> bool:
	return audio_mutado
