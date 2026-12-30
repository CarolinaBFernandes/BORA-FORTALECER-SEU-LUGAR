
extends Area2D

var jogador_perto: bool = false
var jogador: CharacterBody2D = null
var balao: Node = null
var publicacao_iniciada: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _input(event: InputEvent) -> void:
	if jogador_perto and not publicacao_iniciada:
		if event.is_action_pressed("interagir"):
			if event is InputEventKey and event.echo:
				return

			publicar()


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.name == "Player":
		jogador_perto = true
		jogador = body
		mostrar_balao()


func _on_body_exited(body: Node2D) -> void:
	if body == jogador:
		jogador_perto = false
		jogador = null
		esconder_balao()


func mostrar_balao() -> void:
	if is_instance_valid(balao):
		return

	balao = SpeechBalloon.new()
	balao.style = "speech"
	balao.max_width = 110.0
	balao.font_size = 5
	balao.chars_per_second = 22
	balao.z_index = 90

	get_parent().add_child(balao)

	var posicao_base: Vector2 = global_position

	for filho in get_children():
		if filho is Sprite2D:
			posicao_base = filho.global_position
			break

	balao.global_position = posicao_base + Vector2(0, -25)
	balao.say("Aperte 'E' para publicar o jornal.")

	print("Posição da área: ", global_position)
	print("Posição do balão: ", balao.global_position)


func esconder_balao() -> void:
	if is_instance_valid(balao):
		balao.queue_free()
		balao = null


func publicar() -> void:
	if publicacao_iniciada:
		return

	publicacao_iniciada = true
	esconder_balao()
	GameManager.call_deferred("abrir_tela_final")
