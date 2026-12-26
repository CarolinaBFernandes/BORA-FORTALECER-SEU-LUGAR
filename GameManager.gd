
extends Node

# Pontuação inicial do jogo
var sinal_credibilidade: int = 25


# Altera a pontuação, limitada entre 0 e 100
func alterar_sinal(valor: int) -> void:
	sinal_credibilidade += valor
	sinal_credibilidade = clampi(sinal_credibilidade, 0, 100)

	print("Sinal de Credibilidade: ", sinal_credibilidade, "%")


# Converte a pontuação percentual em traços de conexão
func get_tracos_conexao() -> int:
	if sinal_credibilidade < 12:
		return 0
	elif sinal_credibilidade < 25:
		return 1
	elif sinal_credibilidade < 37:
		return 2
	elif sinal_credibilidade < 50:
		return 3
	elif sinal_credibilidade < 62:
		return 4
	elif sinal_credibilidade < 75:
		return 5
	elif sinal_credibilidade < 87:
		return 6
	else:
		return 7


# ABRIR A TELA FINAL
func abrir_tela_final() -> void:
	get_tree().change_scene_to_file("res://scenes/TelaFinal.tscn")
